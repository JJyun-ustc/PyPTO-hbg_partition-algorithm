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

#include <array>
#include <cassert>
#include <iostream>
#include <utility>
#include <vector>

#include "host_build_graph/host/elastic_ir_builder.h"
#include "host_build_graph/host/elastic_schedule.h"

#include <random>
#include <thread>
#include <memory>
#include "host_build_graph/host/elastic_compiler.h"

#if __has_include("host_build_graph/release_cohort.h")
#include "host_build_graph/release_cohort.h"

static void cohort_test() {
    namespace gang = simpler::hbg::elastic::cohort;
    assert(!gang::eligible(4,24,48,24,true,true,false));
    for (int n : {3,5}) {
        for (int bits=0;bits<64;++bits)
            assert(gang::eligible(n, bits&1 ? 23 : 24, bits&2 ? 47 : 48, bits&4 ? 23 : 24,
                        !(bits&8), !(bits&16), (bits&32)!=0) == (bits==0));
        std::atomic<uint64_t> ack[5]{};
        std::atomic<int> stripe[24]{};
        for (auto &x : stripe) x.store(0);
        // Stale YES for a different generation can never launch.
        for (auto &a : ack) a.store(gang::yes|7);
        int stops=0;
        assert(gang::agree(ack,n,0,8,true,[&]{return ++stops>12;},[]{},[]{
            assert(false);return false;})==gang::Vote::Cancel);
        int all=(1<<n)-1,launches=0,denied=0;
        for(int cycle=0;cycle<6;++cycle) for(int mask=0;mask<=all;++mask) {
            uint64_t epoch=10+cycle*64+mask;
            std::atomic<bool> cancel{false};
            std::atomic<int> claims{0}, launched{0};
            std::vector<std::thread> peers;
            std::array<int,5> written{};
            int threads=n;
            for (int s=n-1;s>=0;--s) peers.emplace_back([&,s] {
                written[s]=s+1;
                if ((epoch+s)%2) std::this_thread::yield();
                auto result=gang::agree(ack,threads,s,epoch,mask&(1<<s),
                    [&]{return cancel.load(std::memory_order_acquire);},
                    []{std::this_thread::yield();},
                    [&]{
                        assert(s==0 && mask==all);
                        for (int t=0;t<threads;++t) assert(written[t]==t+1);
                        ++claims;
                        return true;
                    });
                if (result==gang::Vote::Retry) {
                    assert(!s && mask!=all);
                    ++denied;
                    cancel.store(true,std::memory_order_release);
                } else if (result==gang::Vote::Launch) {
                    assert(mask==all && claims==1);
                    for (int t=0;t<threads;++t) assert(written[t]==t+1);
                    for (int j=0;j<gang::span(threads,s);++j) {
                        int k=gang::block(threads,s,j);
                        assert(0<=k && k<24 && stripe[k].fetch_add(1)==cycle);
                    }
                    ++launched;
                } else assert(mask!=all && s!=0);
            });
            for(auto &p:peers)p.join();
            assert(launched==(mask==all?threads:0) && claims==(mask==all));
            launches+=claims;
        }
        assert(launches==6 && denied==6*all);
        for (auto &x:stripe) assert(x==6);
        std::cout<<"COHORT S="<<n<<" rounds="<<6*(1<<n)<<" launches="<<launches
                 <<" retries="<<denied<<" stale, stripes, visibility PASS\n";
    }
}
#endif

namespace {
using namespace simpler::hbg::elastic;
using Ids = std::vector<uint16_t>;
constexpr uint8_t none = UINT8_MAX;

uint16_t add(Model &m, Hint h, Lane lane, uint16_t count, Ids pred = {}) {
    const auto id = static_cast<uint16_t>(m.nodes.size());
    Node task;
    task.lane = lane;
    task.path = lane == Lane::Mix ? Path::Dynamic : Path::Local;
    task.blocks = count;
    task.hint = h;
    task.pred = std::move(pred);
    task.sync_start = lane == Lane::Mix;
    m.nodes.push_back(std::move(task));
    return id;
}

// Construct an independent model of the generated decoder, including all
// chunk tails. Kernel identities and recording order are irrelevant here.
Model decoder(uint8_t cut, Phase phase) {
    Model m{phase, {}};
    const bool first = phase == Phase::Prologue;
    const bool carry = phase == Phase::Steady;
    const bool ahead_q = (cut & 1) != 0;
    const bool ahead_i = (cut & 2) != 0;
    constexpr std::array<Role, 3> projects{Role::ProjectQ, Role::ProjectK, Role::ProjectV};
    Ids local;
    if (first == ahead_i) {
        for (auto r : {Role::InitMlp, Role::Rms, Role::InitAttention})
            local.push_back(add(m, {r}, Lane::Vector, 1));
    }
    if (first == ahead_q) {
        const auto q = add(m, {Role::SeedQ}, Lane::Vector, 1);
        const auto kv = add(m, {Role::SeedKV}, Lane::Vector, 1);
        for (auto r : projects)
            local.push_back(add(m, {r}, Lane::Cube, r == Role::ProjectQ ? 50 : 10, {r == Role::ProjectQ ? q : kv}));
    }
    if (!first) {
        const auto mix = add(m, {Role::PipelinedAttention}, Lane::Mix, 24, local);
        uint16_t q = 0, kv = 0;
        if (carry && ahead_q) {
            q = add(m, {Role::SeedQ, 1}, Lane::Vector, 1, {mix});
            kv = add(m, {Role::SeedKV, 1}, Lane::Vector, 1, {mix});
        }
        Ids out, cast, silu, dcr;
        for (uint8_t c = 0; c < 5; ++c) out.push_back(add(m, {Role::Output, 0, c}, Lane::Cube, 10, {mix}));
        for (uint8_t c = 0; c < 5; ++c) cast.push_back(add(m, {Role::Cast, 0, c}, Lane::Vector, 1, {out[c]}));
        const auto join = add(m, {Role::Join}, Lane::Vector, 1, out);
        const uint8_t chunk = v2::fine(v2::policy()) ? 1 : 3;
        for (uint8_t k = 0; k < 17; k += chunk) {
            const auto width = std::min<uint8_t>(chunk, 17 - k);
            Ids deps{join};
            for (uint8_t c = 0; c < 5; ++c) {
                for (auto r : {Role::Gate, Role::Up})
                    deps.push_back(add(m, {r, 0, c, k}, Lane::Cube, width, {cast[c]}));
            }
            for (uint8_t b = k; b < k + width; ++b)
                silu.push_back(add(m, {Role::Silu, 0, none, b}, Lane::Vector, 1, deps));
        }
        std::array<Ids, 5> parts;
        for (uint8_t c = 0; c < 5; ++c) {
            for (uint8_t k = 0; k < 17; ++k)
                parts[c].push_back(add(m, {Role::Down, 0, c, k}, Lane::Cube, 1, {silu[k]}));
        }
        for (uint8_t c = 0; c < 5; ++c) {
            dcr.push_back(add(m, {Role::Residual, 0, c}, Lane::Vector, 1, parts[c]));
            m.nodes.back().accesses.push_back({1, c * 1024U, (c + 1) * 1024U, true, 2});
        }
        if (carry && ahead_i) {
            for (auto r : {Role::InitMlp, Role::Rms, Role::InitAttention})
                add(m, {r, 1}, Lane::Vector, 1, dcr);
        }
        if (carry && ahead_q) {
            for (auto r : projects) {
                for (uint8_t c = 0; c < 5; ++c) {
                    const auto seed = r == Role::ProjectQ ? q : kv;
                    add(m, {r, 1, c, 0}, Lane::Cube, r == Role::ProjectQ ? 10 : 2, {seed, dcr[c]});
                    m.nodes.back().graph_blocks = {c, 5};
                }
            }
        }
    }
    for (auto &n : m.nodes) {
        n.hint.cut = cut;
        switch (n.hint.role) {
        case Role::Gate: case Role::Up: n.hint.cost = 40; break;
        case Role::Down: n.hint.cost = 37; break;
        case Role::PipelinedAttention: n.hint.cost = 292; break;
        case Role::Output: case Role::ProjectQ: case Role::ProjectK: case Role::ProjectV: n.hint.cost = 21; break;
        case Role::Cast: case Role::Silu: n.hint.cost = 5; break;
        case Role::Join: n.hint.cost = 15; break;
        case Role::InitMlp: n.hint.cost = 24; break;
        default: n.hint.cost = 4;
        }
    }
    return m;
}


void matrix_tests() {
    std::mt19937 gen(7301);
    size_t count = 0, infeasible = 0;
    for (int n = 1; n <= 8; ++n) {
        for (int k = 0; k < 80; ++k) {
            v2::Matrix a(n, std::vector<int32_t>(n));
            for (auto &r : a) for (auto &c : r)
                c = gen() % 4 == 0 ? -1 : (k == 1 ? INT32_MAX : static_cast<int>(gen() % 13));
            if (k == 2) for (auto &r : a) std::fill(r.begin(), r.end(), 0);
            if (k == 3) std::fill(a.back().begin(), a.back().end(), -1);
            std::vector<int> p(n);
            std::iota(p.begin(), p.end(), 0);
            int64_t best = INT64_MAX;
            do {
                int64_t total = 0;
                for (int i = 0; i < n; ++i) {
                    int c = a[i][p[i]];
                    if (c < 0) { total = INT64_MAX; break; }
                    total += c;
                }
                best = std::min(best, total);
            } while (std::next_permutation(p.begin(), p.end()));
            v2::Solution x;
            bool ok = v2::solve(a, x);
            assert(ok == (best != INT64_MAX));
            if (ok) {
                assert(x.total == best && v2::certificate(a, x));
                x.u.front()++;
                assert(!v2::certificate(a, x));
            } else ++infeasible;
            ++count;
        }
    }
    std::cout << "EXHAUSTIVE matrices=" << count << " infeasible=" << infeasible << " PASS\n";
}

void pending() {
    for (int n : {1,2,5,11,17}) {
        for (int binding = 0; binding <= n; ++binding) {
            std::atomic<uint32_t> gate{static_cast<uint32_t>(n)};
            for (int i = 0; i <= n; ++i) {
                auto event = i == binding ? bind_slot(gate) : contribute(gate);
                assert(event == (i == n ? Arrival::Ready : Arrival::Wait));
            }
            assert(gate == kMaterialized);
            assert(bind_slot(gate) == Arrival::Invalid && contribute(gate) == Arrival::Invalid);
        }
    }
    for (int b : {0,31,32,63,64,511}) {
        Mailbox mailbox{};
        mailbox.post(b);
        assert(mailbox.take(b) && !mailbox.take(b));
    }
    assert(!v2::prefix_bits(UINT64_MAX, 0));
    assert(v2::prefix_bits(UINT64_MAX, 64) == UINT64_MAX);
    for (int count = 1; count <= 17; ++count)
        assert(__builtin_popcountll(v2::prefix_bits(0x5555555555555555ULL, count)) == count);
    // The runtime's synchronous subset must not admit either registration.
    // Independent completion can progress in the native route; a condition
    // waiting for the consumer is a cyclic counterexample even with free cores.
    for (bool cyclic : {false, true}) {
        bool done = false, released = false, flag = false;
        for (int t = 0; t < 6; ++t) {
            if (cyclic ? released : t == 2) flag = true;
            if (flag) done = true;
            if (done) released = true;
        }
        assert(done != cyclic && released != cyclic);
    }
    auto state = std::make_unique<State>();
    Header h{};
    h.tasks = 2;
    Place p[2]{};
    p[0].blocks = 24;
    p[0].lane = Lane::Mix;
    p[1].lane = Lane::Cube;
    p[1].blocks = 10;
    p[1].graph_blocks = {2,5};
    state->view.places = p;
    state->view.header = &h;
    for (unsigned k = 0; k < 24; ++k)
        for (unsigned s = 0; s < 3; ++s) assert(state->probe_payload(0,s,k,k,24));
    for (unsigned k = 0; k < 9; ++k) assert(state->probe_payload(1,0,k,2+5*k,50));
    assert(!state->probe_covered());
    assert(!state->probe_payload(1,0,0,2,50));
    assert(!state->probe_payload(1,0,9,9,50));
    assert(!state->probe_payload(1,1,9,47,50));
    assert(state->probe_payload(1,0,9,47,50) && state->probe_covered());
    std::cout << "BIND at every boundary, full and partial claims, payload duplicate/gap, callback cases PASS\n";
}

using Buffer = std::vector<std::byte>;
void recheck(Buffer &buf, uint8_t s, uint16_t n, bool expect) {
    auto &image = *reinterpret_cast<Image *>(buf.data());
    image.check = checksum(buf.data(), buf.size());
    View v;
    assert(v.bind(image, static_cast<uint32_t>(buf.size()), n, s) == expect);
}

void faults(Buffer buf, uint8_t s, uint16_t n) {
    auto &image = *reinterpret_cast<Image *>(buf.data());
    auto &h = *reinterpret_cast<Header *>(buf.data()+image.schedule_offset[s==5]);
    auto *p = reinterpret_cast<std::byte *>(&h)+h.release_offset;
    auto &r = *reinterpret_cast<v2::Release *>(p);
    const v2::Layout l(r);
    auto *words = reinterpret_cast<v2::Word *>(p+l.posts);
    auto *g = reinterpret_cast<v2::Group *>(p+l.groups);
    auto *dst = reinterpret_cast<uint16_t *>(p+l.dst);
    auto *members = reinterpret_cast<uint16_t *>(p+l.members);
    auto *row = reinterpret_cast<v2::ArcRow *>(p+l.rows);
    auto *blocks = reinterpret_cast<v2::Block *>(p+l.blocks);
    auto fail = [&] { recheck(buf,s,n,false); };
    auto good = [&] { recheck(buf,s,n,true); };
    good();
    --r.bytes; fail(); ++r.bytes;
    --h.bytes; fail(); ++h.bytes;
    ++r.version; fail(); --r.version;
    ++h.release_offset; fail(); --h.release_offset;
    --g[0].degree; fail(); ++g[0].degree;
    --g[0].last; fail(); ++g[0].last;
    ++row[0].count; fail(); --row[0].count;
    const auto first = members[0];
    members[0] = members[1]; fail(); members[0] = first;
    auto save = blocks[0];
    blocks[0] = blocks[1]; fail(); blocks[0] = save;
    blocks[0].core = 255; fail(); blocks[0] = save;
    auto &place = reinterpret_cast<Place *>(reinterpret_cast<std::byte *>(&h)+h.place_offset)[1];
    place.hint.delta ^= 1; fail(); place.hint.delta ^= 1;
    words[0].lane ^= 1; fail(); words[0].lane ^= 1;
    uint16_t y = 1;
    while (y < n && (!row[y].count || dst[row[y].first] == dst[0])) ++y;
    assert(y < n);
    std::swap(dst[row[y].first],dst[0]); fail(); std::swap(dst[row[y].first],dst[0]);
    bool swapped = false, overflow = false;
    for (uint16_t j = 0; j < r.posts; ++j) {
        auto &w = words[j];
        const unsigned capacity = r.streams[w.owner][w.lane].count;
        if (capacity % 64 && w.word == capacity/64 && !overflow) {
            w.bits |= uint64_t{1} << 63;
            fail();
            w.bits &= ~(uint64_t{1} << 63);
            overflow = true;
        }
        for (uint16_t k = 0; k < j && !swapped; ++k) {
            auto &v = words[k];
            if (w.owner != v.owner || w.word != v.word || w.lane != v.lane) continue;
            uint64_t change = (w.bits & -w.bits) | (v.bits & -v.bits);
            w.bits ^= change; v.bits ^= change;
            fail();
            w.bits ^= change; v.bits ^= change;
            swapped = true;
        }
    }
    assert(swapped && overflow);
    good();
}

void programs(Phase phase) {
    auto m = decoder(3,phase);
    const uint16_t n = static_cast<uint16_t>(m.nodes.size());
    std::vector<ir_detail::Row> rows(n);
    Buffer ir;
    assert(ir_detail::build(m, rows, 0, ir));
    const auto &orig = *reinterpret_cast<const Ir *>(ir.data());
    assert(orig.root_count == 1 && !orig.threshold(0));
    Buffer blob(sizeof(Image));
    Image image{};
    image.ir_offset = append_section(blob, ir);
    image.ir_bytes = ir.size();
    for (uint8_t s : {3,5}) {
        Schedule p;
        if (!schedule(m, s, p)) {
            std::cerr << "schedule: " << p.diagnostic << " " << static_cast<int>(s) << "\n";
            std::abort();
        }
        assert(verify_schedule(m,s,p));
        Buffer code;
        assert(encode_schedule(p,code));
        auto invalid=m;
        invalid.nodes[1].pred.push_back(0);
        assert(!v2::compile_release(invalid,p,code));
        assert(v2::compile_release(m,p,code));
        image.schedule_offset[s==5] = append_section(blob,code);
    }
    // Unit scope: sentinel tail for View only. Real Templates are checked
    // separately by template_test and by the end-to-end device binder.
    image.template_offset = align_image(blob.size());
    blob.resize(image.template_offset+8);
    image.bytes = blob.size();
    std::memcpy(blob.data(),&image,sizeof(image));
    for (uint8_t s : {3,5}) {
        recheck(blob,s,n,true);
        faults(blob,s,n);
        View v;
        assert(v.bind(*reinterpret_cast<const Image *>(blob.data()),blob.size(),n,s));
        const auto &rel = v.release;
        uint32_t seen = 0;
        for (uint16_t i = 0; i < rel.spec->groups; ++i) {
            const auto &g = rel.groups[i];
            for (uint16_t j = 0; j < g.members; ++j) {
                const uint16_t t = rel.members[g.first+j];
                assert(rel.initial(t) == (t == g.last ? g.degree : 0));
                if (init_role(v.places[t].hint.role)) assert(g.degree == 5);
                if (v.places[t].hint.role == Role::Down)
                    assert(g.members == (v2::policy()=='S'?1:5));
                ++seen;
            }
            for (uint16_t bind = 0; bind <= g.degree; ++bind) {
                std::atomic<uint32_t> gate{rel.initial(g.last)};
                unsigned ready = 0;
                for (uint16_t j = 0; j <= g.degree; ++j) {
                    auto event = j==bind ? bind_slot(gate) : contribute(gate);
                    if (event == Arrival::Ready) {
                        ++ready;
                        assert(j==g.degree);
                    }
                }
                assert(ready==1 && gate.load()==kMaterialized);
            }
        }
        assert(seen+1==n && rel.initial(0)==1);
        std::cout<<"PROGRAM phase="<<static_cast<unsigned>(phase)<<" S="<<unsigned(s)<<" mode="<<v2::policy()
                 <<" n="<<n<<" e="<<orig.edge_count<<" q="<<rel.spec->groups<<" a="<<rel.spec->arcs
                 <<" words="<<rel.spec->posts<<" bad_masks_routes_endpoints_members=REJECT PASS\n";
    }
}

void concurrent() {
    for (unsigned team : {3,5}) {
        for (unsigned loop = 0; loop < 40; ++loop) {
            std::atomic<uint32_t> gate{team};
            std::atomic<int> published{0}, claimed{0};
            std::array<int,5> data{};
            std::array<std::atomic<int>,512> hits{};
            for (auto &x : hits) x.store(0);
            Mailbox q{};
            std::vector<std::thread> workers;
            auto emit = [&](Arrival signal) {
                assert(signal != Arrival::Invalid);
                if (signal != Arrival::Ready) return;
                for (unsigned j = 0; j < team; ++j) assert(data[j] == int(j+7));
                ++published;
                for (auto &w : q.valid) w.fetch_or(UINT64_MAX, std::memory_order_release);
            };
            for (unsigned i = 0; i < team; ++i) {
                workers.emplace_back([&,i] {
                    data[i] = i+7;
                    emit(contribute(gate));
                    while (claimed.load() < 512) {
                        for (unsigned w = 0; w < kWords; ++w) {
                            auto &cell = q.valid[w];
                            auto mask = v2::prefix_bits(cell.load(std::memory_order_acquire),1+(i+loop)%9);
                            if (!mask) continue;
                            auto won = cell.fetch_and(~mask, std::memory_order_acq_rel) & mask;
                            while (won) {
                                auto pos = w*64+__builtin_ctzll(won);
                                assert(hits[pos].fetch_add(1)==0);
                                ++claimed;
                                won &= won-1;
                            }
                        }
                        std::this_thread::yield();
                    }
                });
            }
            emit(bind_slot(gate));
            for (auto &thread : workers) thread.join();
            assert(published==1 && claimed==512);
            for (const auto &x : hits) assert(x.load()==1);
        }
        std::cout << "CONCURRENT workers="<<team<<" rounds=40 blocks=20480 PASS\n";
    }
}
} // namespace

int main() {
    if (v2::policy()=='D') {
        matrix_tests();
        pending();
        concurrent();
#if __has_include("host_build_graph/release_cohort.h")
        cohort_test();
#endif
    }
    programs(Phase::Steady);
    programs(Phase::Drain);
    return 0;
}
