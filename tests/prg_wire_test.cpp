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

#include "hbg_graph_image_test_support.h"
#include "host_build_graph/host/prg/archive.h"
#include "host_build_graph/host/prg/recipe.h"

using namespace simpler::hbg::prg;

namespace {

TEST(LinkedImage, AcceptsUpstreamFixturesWithoutCopyingNativeCsr) {
    std::array<uint64_t, 32> storage{};
    for (auto root : {TestRoot::ORDINARY, TestRoot::PREDICATED, TestRoot::DUMMY}) {
        const auto image = make_test_definition(1, reinterpret_cast<uintptr_t>(storage.data()), 1, root);
        const auto &graph = *reinterpret_cast<const Graph *>(image.data());
        EXPECT_TRUE(valid_recipe(graph));
    }
}

TEST(LinkedImage, RejectsCorruptionBeforeAdmission) {
    std::array<uint64_t, 32> storage{};
    for (auto defect : {TestEdDefect::CANDIDATE_ON_ROOT, TestEdDefect::CANDIDATE_WITH_PREDICATE,
                        TestEdDefect::CANDIDATE_ON_DUMMY}) {
        const auto bad = make_test_definition(1, reinterpret_cast<uintptr_t>(storage.data()), 1,
                                              TestRoot::ORDINARY, defect);
        EXPECT_FALSE(valid_recipe(*reinterpret_cast<const Graph *>(bad.data())));
    }
    const auto good = make_test_definition(1, reinterpret_cast<uintptr_t>(storage.data()));
    auto mutate = [&](auto action) {
        auto image = good;
        auto &g = *reinterpret_cast<Graph *>(image.data());
        action(g, image.data());
        EXPECT_FALSE(valid_recipe(g));
    };
    mutate([](Graph &g, std::byte *) { ++g.off_fanin_offsets; });
    mutate([](Graph &g, std::byte *p) {
        auto &t = *reinterpret_cast<simpler::hbg::TensorData *>(p + g.off_tensors);
        t.is_contiguous = true;
        t.start_offset = 0;
        t.extent_elem_cache = UINT64_MAX;
    });
    mutate([](Graph &g, std::byte *) { --g.total_bytes; });
    mutate([](Graph &g, std::byte *) { --g.execution_storage_bytes; });
    mutate([](Graph &g, std::byte *) { ++g.required_heap; });
    mutate([](Graph &g, std::byte *) { g.scalar_arg_count = INT32_MAX; });
    mutate([](Graph &g, std::byte *p) { *reinterpret_cast<uint16_t *>(p + g.off_fanout_indices) = 0; });
    mutate([](Graph &g, std::byte *p) { *reinterpret_cast<uint16_t *>(p + g.off_fanin_indices) = 1; });
    mutate([](Graph &g, std::byte *p) {
        reinterpret_cast<SubTaskDefinition *>(p + g.off_sub_tasks)->total_required_subtasks = 0;
    });
    mutate([](Graph &g, std::byte *p) {
        reinterpret_cast<GraphScalarInheritance *>(p + g.off_scalar_inheritance)[0] =
            GraphScalarInheritance::from_boundary(g.boundary_scalar_count);
    });
}

TEST(LinkedImage, TwoDefinitionsAlternatingBindingsAndPredicateReads) {
    std::array<uint64_t, 32> a{}, b{};
    const auto x = make_test_definition(1, reinterpret_cast<uintptr_t>(a.data()), 1, TestRoot::ORDINARY);
    const auto y = make_test_definition(2, reinterpret_cast<uintptr_t>(b.data()), 1, TestRoot::PREDICATED);
    const TestDefinitionObject first(x), second(y);
    auto check = [](const auto &bytes, const auto &framed, uintptr_t actual, uint64_t scalar, bool predicated) {
        OuterHeap heap(bytes, 0xff);
        ASSERT_TRUE(valid_recipe(*framed.definition()));
        auto *base = heap.initialize_execution(framed, actual, scalar);
        ASSERT_NE(base, nullptr);
        auto &outer = *base->outer_slot;
        outer.to_descriptor().task_id = TaskId::make_global(1);
        outer.graph_context = nullptr;
        auto *body = graph_execution_localize(outer, framed.view(), true);
        ASSERT_NE(body, nullptr);
        EXPECT_EQ(body->fanin_offsets, nullptr);
        ASSERT_EQ(graph_execution_materialize_slice(outer, *body, framed.view(), 1), GraphMaterializeResult::PENDING);
        ASSERT_EQ(graph_execution_materialize_slice(outer, *body, framed.view(), 1), GraphMaterializeResult::MATERIALIZED);
        auto &root = body->task_at(0);
        EXPECT_EQ(root.payload.scalar_data()[0], scalar);
        EXPECT_EQ(root.slot.ed_flags, 0);
        EXPECT_EQ(root.payload.tensor_data()[0].buffer.addr, actual);
        EXPECT_EQ(root.slot.task_attrs.has_predicate(), predicated);
        if (predicated) EXPECT_GE(root.payload.predicate.addr, actual);
        graph_execution_mark_completed(*body);
    };
    check(x, first, reinterpret_cast<uintptr_t>(b.data()), 45, false);
    check(y, second, reinterpret_cast<uintptr_t>(a.data()), 42, true);
    check(x, first, reinterpret_cast<uintptr_t>(a.data()), 101, false);
}

TEST(LinkedImage, MaterializedDescriptorPatchIsVisibleToPayload) {
    std::array<uint64_t, 32> a{};
    const auto image = make_test_definition(1, reinterpret_cast<uintptr_t>(a.data()));
    TestDefinitionObject frame(image);
    OuterHeap heap(image);
    auto *base = heap.initialize_execution(frame, reinterpret_cast<uintptr_t>(a.data()), 19);
    ASSERT_NE(base, nullptr);
    auto &outer = *base->outer_slot;
    outer.to_descriptor().task_id = TaskId::make_global(1);
    outer.graph_context = nullptr;
    auto *body = graph_execution_localize(outer, frame.view(), true);
    ASSERT_NE(body, nullptr);
    ASSERT_EQ(graph_execution_materialize_slice(outer, *body, frame.view(), 2), GraphMaterializeResult::MATERIALIZED);
    auto &operand = body->task_at(0).payload.tensor_data()[0];
    const auto source = operand.buffer.addr;
    const auto offset = operand.start_offset;
    const auto extent = static_cast<uint32_t>(operand.buffer.size);
    Program p{};
    p.instances.length = 2;
    p.patches.length = 1;
    p.backing = extent;
    p.alignment = alignof(uint64_t);
    Instance instances[2]{};
    instances[1].patch_count = 1;
    Rebase patch{1, 0, 0, extent, source};
    View v{};
    v.header = &p;
    v.instances = instances;
    v.patches = &patch;
    std::vector<uint8_t> backing(extent + p.alignment);
    ASSERT_TRUE(v.relocate(0,body->task_tensor_pool,body->consumed_tensor_args,backing.data()));
    EXPECT_EQ(operand.buffer.addr,source);
    patch.offset++;
    EXPECT_FALSE(v.relocate(1,body->task_tensor_pool,body->consumed_tensor_args,backing.data()));
    patch.offset--;
    ASSERT_TRUE(v.relocate(1,body->task_tensor_pool,body->consumed_tensor_args,backing.data()));
    EXPECT_EQ(operand.buffer.addr,reinterpret_cast<uintptr_t>(backing.data()));
    EXPECT_EQ(operand.buffer.size,extent);
    EXPECT_EQ(operand.start_offset,offset);
    EXPECT_EQ(body->boundary_tensors[0].buffer.addr,source);
    graph_execution_mark_completed(*body);
}

TEST(LinkedImage, RejectsTensorAddressBeyondFramedObject) {
    std::array<uint64_t, 32> a{};
    const auto image = make_test_definition(1, reinterpret_cast<uintptr_t>(a.data()));
    TestDefinitionObject frame(image);
    OuterHeap heap(image);
    auto *base = heap.initialize_execution(frame, reinterpret_cast<uintptr_t>(a.data()), 19);
    ASSERT_NE(base, nullptr);
    auto &outer = *base->outer_slot;
    outer.to_descriptor().task_id = TaskId::make_global(1);
    outer.graph_context = nullptr;
    auto *body = graph_execution_localize(outer, frame.view(), true);
    ASSERT_NE(body, nullptr);
    auto &g = *reinterpret_cast<Graph *>(frame.mutable_section() + TestDefinitionObject::image_offset());
    g.off_tensors = g.total_bytes;
    EXPECT_EQ(graph_execution_materialize_slice(outer, *body, frame.view(), 2), GraphMaterializeResult::INVALID);
}

TEST(LinkedImage, ExactComparisonOnSameIdentityAndGeometryChange) {
    Signature key;
    std::array<uint64_t, 32> storage{};
    auto image = make_test_definition(1, reinterpret_cast<uintptr_t>(storage.data()));
    const auto &graph = *reinterpret_cast<const Graph *>(image.data());
    auto sign = [&](size_t length) {
        key.begin();
        key.add(graph.graph_key);
        key.region("definition");
        key.append(image.data(), length);
        return key.finish();
    };
    ASSERT_FALSE(sign(image.size()));
    ASSERT_TRUE(sign(image.size()));
    // Even a digest collision cannot change the result of finish().
    auto *tensor = reinterpret_cast<simpler::hbg::TensorData *>(image.data() + graph.off_tensors);
    ++tensor->start_offset;
    EXPECT_FALSE(sign(image.size()));
    EXPECT_GT(key.difference(), 0u);
    EXPECT_STREQ("definition", key.change());
    EXPECT_TRUE(sign(image.size()));
    EXPECT_FALSE(sign(image.size() - 1));
    EXPECT_FALSE(sign(image.size()));
    EXPECT_TRUE(sign(image.size()));
}

}  // namespace
