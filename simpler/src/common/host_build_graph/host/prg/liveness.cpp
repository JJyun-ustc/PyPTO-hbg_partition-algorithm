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

#include "host_build_graph/host/prg/compiler.h"

namespace simpler::hbg::prg {
namespace {

struct Event {
    uint64_t byte;
    uint32_t index;
    bool opening;

    bool operator<(const Event &other) const {
        if (byte != other.byte) return byte < other.byte;
        if (opening != other.opening) return opening < other.opening;
        return index < other.index;
    }
};

class LocalOrder {
    std::pmr::vector<uint64_t> bits_;
    Row base_;
    Row stride_;
    const Compiler &model_;

public:
    explicit LocalOrder(Compiler &model) : bits_(&model.scratch), base_(&model.scratch), stride_(&model.scratch),
                                          model_(model) {}

    bool construct() {
        for (const Shell &shell : model_.shells) {
            const uint32_t width = (shell.size + 63) / 64;
            const uint64_t length = uint64_t(width) * shell.size;
            if (length > UINT32_MAX - bits_.size()) return false;
            const size_t base = bits_.size();
            bits_.resize(base + length);
            for (uint32_t id = shell.first; id <= shell.terminal(); ++id) {
                base_.push_back(static_cast<uint32_t>(base + (id - shell.first) * width));
                stride_.push_back(shell.first);
                auto *ancestors = bits_.data() + base_.back();
                for (uint32_t pred : model_.inputs[id]) {
                    if (pred < shell.first) continue;
                    if (pred >= id) return false;
                    const auto *prior = bits_.data() + base_[pred];
                    for (uint32_t w = 0; w < width; ++w) ancestors[w] |= prior[w];
                    const uint32_t bit = pred - shell.first;
                    ancestors[bit / 64] |= uint64_t{1} << (bit % 64);
                }
            }
        }
        return true;
    }

    bool before(uint32_t source, uint32_t target) const {
        if (source >= target || source < stride_[target]) return false;
        const uint32_t bit = source - stride_[target];
        return (bits_[base_[target] + bit / 64] >> (bit % 64)) & 1;
    }
};

struct Touch {
    uint32_t node;
    bool write;
    bool first;
    bool first_write;
    bool last;
    bool last_write;
};

class Frontier {
    Compiler &model_;
    const LocalOrder &order_;
    Row writers_;
    Row readers_;
    std::pmr::vector<Touch> touches_;

    bool link(uint32_t predecessor, uint32_t target) {
        const Shell &earlier = model_.shells[model_.nodes[predecessor].shell];
        if (model_.program.level == Level::Ownership) predecessor = earlier.terminal();
        return model_.depend(predecessor, target);
    }

public:
    Frontier(Compiler &model, const LocalOrder &order) :
        model_(model), order_(order), writers_(&model.scratch), readers_(&model.scratch), touches_(&model.scratch) {}

    void reset() {
        writers_.clear();
        readers_.clear();
    }

    bool visit(const Row &active, uint32_t first, uint32_t end) {
        touches_.clear();
        bool written = false;
        for (uint32_t i = first; i < end; ++i) {
            const Access &access = model_.accesses[active[i]];
            if (!touches_.empty() && access.node == touches_.back().node) {
                touches_.back().write |= access.write;
            } else {
                touches_.push_back({access.node, access.write, true, true, true, true});
            }
            written |= access.write;
        }
        for (uint32_t i = 0; i < touches_.size(); ++i) {
            Touch &right = touches_[i];
            for (uint32_t j = 0; j < i; ++j) {
                Touch &left = touches_[j];
                if (!order_.before(left.node, right.node)) continue;
                right.first = false;
                if (left.write) right.first_write = false;
                left.last = false;
                if (right.write) left.last_write = false;
            }
            if (right.first) {
                for (uint32_t w : writers_) if (!link(w, right.node)) return false;
            }
            if (right.write && right.first_write) {
                for (uint32_t r : readers_) if (!link(r, right.node)) return false;
            }
        }
        if (written) {
            writers_.clear();
            readers_.clear();
        }
        for (const Touch &touch : touches_) {
            if (touch.write && touch.last_write) writers_.push_back(touch.node);
            if (!touch.write && touch.last) readers_.push_back(touch.node);
        }
        return true;
    }
};

bool validate_versions(Compiler &model, const Row &active, const Row &writes) {
    const Guard *conditional = nullptr;
    uint32_t definition = 0;
    bool defined = false;
    for (uint32_t index : active) {
        const Access &access = model.accesses[index];
        const Guard &guard = model.operations[access.node].guard;
        if (access.predicate && !defined && !access.initialized) {
            return model.reject("predicate has no dominating unconditional definition");
        }
        if (!defined && access.read && conditional && definition != access.node) {
            bool unmodified = true;
            for (uint32_t writer : writes) {
                const auto &change = model.accesses[writer];
                if (change.node >= definition && change.node < access.node &&
                    change.region.intersects(conditional->operand)) {
                    unmodified = false;
                    break;
                }
            }
            if (access.predicate || !guard.implies(*conditional, unmodified)) {
                return model.reject("conditional output has an unguarded or version-changing consumer");
            }
        }
        if (access.write && !defined) {
            if (access.initialized || (access.dense && !guard.present())) {
                defined = true;
            } else if (guard.present()) {
                if (!access.dense) return model.reject("conditional strided write cannot prove full definition");
                conditional = &guard;
                definition = access.node;
            }
        }
    }
    return true;
}

}  // namespace

bool Compiler::liveness() {
    std::pmr::vector<Event> events(&scratch);
    events.reserve(accesses.size() * 2);
    Row writes(&scratch);
    bool predicated = false;
    for (uint32_t i = 0; i < accesses.size(); ++i) {
        const auto &a = accesses[i];
        if (a.node >= nodes.size() || (i && accesses[i - 1].node > a.node)) return reject("unordered effects");
        if (a.region.empty()) continue;
        events.push_back({a.region.begin, i, true});
        events.push_back({a.region.end, i, false});
        predicated |= a.predicate;
        if (a.write) writes.push_back(i);
    }
    std::sort(events.begin(), events.end());
    LocalOrder order(*this);
    Frontier frontier(*this, order);
    Row active(&scratch);
    for (unsigned pass = 0; pass < 2; ++pass) {
        if (pass && !order.construct()) return reject("invalid local closure");
        uint32_t active_writes = 0;
        size_t cursor = 0;
        while (cursor < events.size()) {
            const uint64_t byte = events[cursor].byte;
            do {
                const Event &event = events[cursor++];
                auto it = std::lower_bound(active.begin(), active.end(), event.index);
                const Access &access = accesses[event.index];
                if (event.opening) {
                    active.insert(it, event.index);
                    active_writes += access.write;
                } else {
                    if (it == active.end() || *it != event.index) return reject("unmatched interval endpoint");
                    active.erase(it);
                    active_writes -= access.write;
                }
            } while (cursor < events.size() && events[cursor].byte == byte);
            if (pass && predicated && !validate_versions(*this, active, writes)) return false;
            if (!active_writes || active.size() < 2) continue;

            if (pass) {
                ++program.fragments;
                frontier.reset();
            }
            for (uint32_t first = 0; first < active.size();) {
                const uint32_t parent = nodes[accesses[active[first]].node].shell;
                uint32_t end = first + 1;
                while (end < active.size() && nodes[accesses[active[end]].node].shell == parent) ++end;
                if (!pass) {
                    for (uint32_t i = first; i < end; ++i) {
                        const Access &lhs = accesses[active[i]];
                        for (uint32_t j = i + 1; j < end; ++j) {
                            const Access &rhs = accesses[active[j]];
                            if (lhs.node == rhs.node || !(lhs.write || rhs.write) || lhs.authorized_pair(rhs)) continue;
                            const size_t prior = inputs[rhs.node].size();
                            if (!depend(lhs.node, rhs.node)) return false;
                            program.repaired += prior != inputs[rhs.node].size();
                        }
                    }
                } else if (!frontier.visit(active, first, end)) {
                    return false;
                }
                first = end;
            }
        }
    }
    return true;
}

}  // namespace simpler::hbg::prg
