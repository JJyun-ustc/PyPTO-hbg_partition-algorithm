/*
 * Copyright (c) PyPTO Contributors.
 * This program is free software, you can redistribute it and/or modify it under the terms and conditions of
 * CANN Open Software License Agreement Version 2.0 (the "License").
 * Please refer to the License for details. You may not use this file except in compliance with the License.
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED,
 * INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY, OR FITNESS FOR A PARTICULAR PURPOSE.
 * See LICENSE in the root of the software repository for the full text of the License.
 * -----------------------------------------------------------------------------------------------------------
 */

#pragma once

#include <functional>
#include <queue>
#include <utility>

#include "host_build_graph/host/elastic_schedule_graph.h"

namespace simpler::hbg::elastic::planning {

struct Priority {
    uint32_t target;
    uint8_t band;
    uint16_t task;

    bool operator>(const Priority &rhs) const {
        return std::tie(target, band, task) > std::tie(rhs.target, rhs.band, rhs.task);
    }
};

using Waiting = std::priority_queue<Priority, std::vector<Priority>, std::greater<Priority>>;
using Event = std::pair<uint32_t, uint16_t>;

struct Slots {
    uint32_t issue{0};
    std::vector<uint32_t> cube;
    std::vector<uint32_t> vector;

    Slots(Machine machine, uint8_t s) :
        cube(machine.capacity(s, Lane::Cube)),
        vector(machine.capacity(s, Lane::Vector)) {}

    static uint8_t available(const std::vector<uint32_t> &until, uint32_t now) {
        for (uint8_t i = 0; i < until.size(); ++i) {
            if (until[i] <= now) return i;
        }
        return kVectors;
    }

    uint8_t free_cluster(uint32_t now) const {
        for (uint8_t i = 0; i < cube.size(); ++i) {
            if (cube[i] <= now && vector[2 * i] <= now && vector[2 * i + 1] <= now) return i;
        }
        return kVectors;
    }

    void hold(Lane lane, uint8_t core, uint32_t end) {
        if (lane == Lane::Vector) {
            vector[core] = end;
        } else {
            cube[core] = end;
            if (lane == Lane::Mix) vector[core * 2] = vector[core * 2 + 1] = end;
        }
    }
};

// Chronological insertion and the one-token shell gate make the latest release
// per resource a sparse modulo calendar. Every interval must end at or before
// the next period boundary, even when its starting residue is free.
class Calendar {
public:
    Calendar(const Model &model, const Flow &flow, Machine machine, uint32_t ii, Schedule &output) :
        model_(model),
        flow_(flow),
        machine_(machine),
        ii_(ii),
        output_(output),
        waiting_(model.nodes.size()),
        issued_(model.nodes.size()) {
        for (uint8_t s = 0; s < machine.owners; ++s) slots_.emplace_back(machine, s);
        output.places.resize(model.nodes.size());
        output.audit.reserve(flow.blocks);
        for (uint16_t t = 0; t < model.nodes.size(); ++t) {
            const Node &node = model.nodes[t];
            auto &place = output.places[t];
            place.start = kMaxTime;
            place.path = node.path;
            place.lane = node.lane;
            place.region = node.region;
            place.hint = node.hint;
            place.blocks = node.blocks;
            place.graph_blocks = node.graph_blocks;
            waiting_[t] = static_cast<uint16_t>(node.pred.size());
            if (waiting_[t] == 0) release(t);
        }
    }

    bool reserve() {
        size_t retired = 0;
        while (now_ <= ii_) {
            while (!done_.empty() && done_.top().first == now_) {
                const auto t = done_.top().second;
                done_.pop();
                if (output_.places[t].finish == 0) {
                    // A dynamically issued kernel still owes one P resolve.
                    p_queue_.push(priority(t));
                    continue;
                }
                ++retired;
                for (const auto u : flow_.next[t]) {
                    if (--waiting_[u] == 0) release(u);
                }
            }
            if (retired == model_.nodes.size()) {
                output_.header.span = now_;
                output_.header.ii = ii_;
                return true;
            }
            if (now_ == ii_) break;
            bool progress = false;
            if (!p_queue_.empty() && p_free_ <= now_) {
                if (!resolve()) return false;
                progress = true;
            }
            if (!gang_queue_.empty()) {
                if (drain_ <= now_) {
                    if (!reserve_gang()) return false;
                    progress = true;
                }
            } else {
                for (uint8_t i = 0; i < machine_.owners; ++i) {
                    if (cube_queue_.empty() && vector_queue_.empty() && mix_queue_.empty()) break;
                    const auto s = static_cast<uint8_t>((i + now_ % machine_.owners) % machine_.owners);
                    if (!reserve_one(s, progress)) return false;
                }
            }
            if (progress) {
                ++now_;
            } else {
                const auto next = next_change();
                if (next <= now_ || next > ii_) return false;
                now_ = next;
            }
        }
        return false;
    }

private:
    Priority priority(uint16_t t) const {
        const Hint &h = model_.nodes[t].hint;
        const uint32_t latest = ii_ - flow_.tail[t];
        // Carried work gets half of its mobility as a target. The remaining
        // slack absorbs the end of the current layer's independent columns.
        const uint32_t slack = latest - flow_.release[t];
        const auto order = h.role == Role::Gate || h.role == Role::Up ? h.tile : h.band;
        return {latest - (h.delta == 1 ? slack / 2 : 0), order, t};
    }

    void release(uint16_t t) {
        const auto &node = model_.nodes[t];
        if (node.path == Path::Control) {
            p_queue_.push(priority(t));
        } else if (gang(node)) {
            gang_queue_.push(priority(t));
        } else if (node.lane == Lane::Mix) {
            mix_queue_.push(priority(t));
        } else {
            (node.lane == Lane::Cube ? cube_queue_ : vector_queue_).push(priority(t));
        }
    }

    bool fits(uint16_t t, uint32_t length, uint32_t resolve = 0) const {
        const uint32_t suffix = flow_.tail[t] - flow_.latency[t];
        return static_cast<uint64_t>(length) + resolve + suffix <= ii_ - now_;
    }

    bool resolve() {
        const auto t = p_queue_.top().task;
        p_queue_.pop();
        const Node &node = model_.nodes[t];
        const bool control = node.path == Path::Control;
        const uint32_t length = control ? cost(node) : 1;
        if (!fits(t, length)) return false;
        p_free_ = now_ + length;
        if (control) {
            output_.places[t].start = now_;
            output_.audit.push_back({t, 0, now_, p_free_, machine_.owners, 0, Lane::Control});
        }
        output_.places[t].finish = p_free_;
        done_.emplace(p_free_, t);
        return true;
    }

    void insert(uint16_t t, uint8_t s, uint8_t core, uint32_t end) {
        const Node &node = model_.nodes[t];
        Place &place = output_.places[t];
        auto &team = slots_[s];
        team.issue = std::max(team.issue, now_) + 1;
        team.hold(node.lane, core, end);
        drain_ = std::max(drain_, end);
        place.start = std::min(now_, place.start);
        output_.audit.push_back({t, issued_[t], now_, end, s, core, node.lane});
        if (++issued_[t] == node.blocks) {
            if (node.path == Path::Local) place.finish = end;
            done_.emplace(end, t);
        }
    }

    bool reserve_one(uint8_t s, bool &progress) {
        const auto &team = slots_[s];
        if (team.issue > now_) return true;
        if (!mix_queue_.empty()) {
            const auto cluster = team.free_cluster(now_);
            if (cluster == kVectors) return true;
            return reserve_block(mix_queue_, s, cluster, progress);
        }
        const uint8_t c = cube_queue_.empty() ? kVectors : Slots::available(team.cube, now_);
        const uint8_t v = vector_queue_.empty() ? kVectors : Slots::available(team.vector, now_);
        if (v == kVectors && c == kVectors) return true;
        const bool vector = c == kVectors || (v != kVectors && cube_queue_.top() > vector_queue_.top());
        auto &queue = vector ? vector_queue_ : cube_queue_;
        return reserve_block(queue, s, vector ? v : c, progress);
    }

    bool reserve_block(Waiting &queue, uint8_t s, uint8_t core, bool &progress) {
        const uint16_t t = queue.top().task;
        const Node &node = model_.nodes[t];
        const uint32_t duration = cost(node);
        if (!fits(t, duration, node.path == Path::Dynamic ? 1U : 0U)) return false;
        insert(t, s, core, now_ + duration);
        if (issued_[t] == node.blocks) queue.pop();
        progress = true;
        return true;
    }

    bool reserve_gang() {
        const uint16_t t = gang_queue_.top().task;
        gang_queue_.pop();
        const Node &node = model_.nodes[t];
        const uint32_t staging = machine_.staging_width(node.lane, node.blocks);
        const uint32_t held = cost(node) + staging - 1;
        if (!fits(t, held, 1)) return false;
        // S threads stage in parallel. Every participating lane is held from
        // the start of staging through the common rendezvous and execution.
        for (uint8_t core = 0; core < staging; ++core) {
            for (uint8_t s = 0; s < machine_.owners && issued_[t] < node.blocks; ++s) {
                if (core < machine_.capacity(s, node.lane)) insert(t, s, core, now_ + held);
            }
        }
        return issued_[t] == node.blocks;
    }

    uint32_t next_change() const {
        uint32_t next = done_.empty() ? kMaxTime : done_.top().first;
        auto consider = [&](uint32_t release) {
            if (release > now_) next = std::min(next, release);
        };
        if (!p_queue_.empty()) consider(p_free_);
        if (!gang_queue_.empty()) {
            consider(drain_);
        } else {
            for (const auto &team : slots_) {
                consider(team.issue);
                if (!cube_queue_.empty() || !mix_queue_.empty()) {
                    for (auto end : team.cube) consider(end);
                }
                if (!vector_queue_.empty() || !mix_queue_.empty()) {
                    for (auto end : team.vector) consider(end);
                }
            }
        }
        return next;
    }

    const Model &model_;
    const Flow &flow_;
    Machine machine_;
    uint32_t ii_;
    Schedule &output_;
    std::vector<uint16_t> waiting_;
    std::vector<uint16_t> issued_;
    std::vector<Slots> slots_;
    uint32_t now_{0};
    uint32_t drain_{0};
    uint32_t p_free_{0};
    Waiting p_queue_, cube_queue_, vector_queue_, mix_queue_, gang_queue_;
    std::priority_queue<Event, std::vector<Event>, std::greater<Event>> done_;
};

inline bool find_period(const Model &model, const Flow &flow, Machine machine, Schedule &result) {
    const auto lower = std::max({flow.rec_mii, flow.res_mii, flow.window_mii});
    uint32_t rejected = 0;
    auto try_period = [&](uint32_t ii) {
        Schedule candidate;
        Calendar calendar(model, flow, machine, ii, candidate);
        if (!calendar.reserve()) {
            ++rejected;
            return false;
        }
        result = std::move(candidate);
        return true;
    };
    if (lower > flow.upper) return false;
    if (!try_period(lower)) {
        uint32_t lo = lower;
        uint32_t step = std::max<uint32_t>(1, lower / 8);
        for (;;) {
            if (lo == flow.upper) return false;
            const auto hi = lo + std::min(flow.upper - lo, step);
            if (try_period(hi)) break;
            lo = hi;
            step = std::min<uint32_t>(step, kMaxTime / 2) * 2;
        }
        // Keep only successful tables. Mobility-sensitive list scheduling is
        // heuristic, so rejected periods are not an optimality certificate.
        while (result.header.ii - lo > 1) {
            const uint32_t mid = lo + (result.header.ii - lo) / 2;
            if (!try_period(mid)) lo = mid;
        }
    }
    result.header.conflicts = rejected;
    return true;
}

}  // namespace simpler::hbg::elastic::planning
