# Predicated release graphs

This directory defines HBG's PRG wire format and hardware policy. Build the compiler, host runtime, AICPU runtime and orchestration library together. The InCore ABI and model kernels are unchanged. A single U build selects a plan through `HBG_OPT_LEVEL`. Leaving it unset selects the compatibility executor. A graph-free flat submission follows that path at every level.

|Level|Semantics|
|---|---|
|0|Compatibility execution and the standard graph carrier.|
|1|A generation-owned definition archive and offset relocator. The compatibility scheduler keeps one resolver and borrows its completion rings from the retained arena.|
|2|Compact release templates, shell barriers for conflicts and an exclusive scheduler per partition. Each group has one member. Owners handle local arrivals, completion reduction and lane reservations.|
|3|Exact fragment frontiers, partial release, capacity-bounded groups, immediate predicate short circuits and guarded modulo-two scratch placement.|
|4|Measured service and slack may grant extra materialization permits within a bounded window. Surplus pollers can retire for the rest of the invocation.|

## Caller contract

* Keep all entry leases live and exclusive through completion. One device address space must describe each backing region consistently. Distinct virtual ranges may not be aliases through secondary mappings. An allocation's identity and its latest writer are independent facts.
* Declare every effect within the supplied tensor ranges, including indirect indices. Manual scopes, `manual_dep` and `NO_DEP` assert that original intra-shell synchronization handles cooperative work. No such exemption crosses a shell or covers predicate reads. Private scratch never escapes its invocation.
* A conditionally skipped store preserves existing bytes. Each later read requires initialized input, a proven definition or a stable guard implying the defining predicate. A dynamic block that may require a deferred hardware event must use the supported completion mailbox.
* Graph bodies must be pure definitions under the registered function, exact Config type and value, validated tensor geometry, access modes and within-alias displacements. Put construction inputs in Config. Changing values that select topology through untracked globals, body side effects or raw pointer aliases violates this contract. Boundary scalars are for inheritance into a new invocation. They may not silently change its recorded graph. An explicit graph ID must uniquely name the graph in its callable.
* A failure before launch invalidates the plan. Do not retry an execution that might already have launched. Code unload, concurrent environment mutation, driver bypass and unfenced device access are outside this contract.

## Scratch eligibility

A view can participate only when its entire overlapping descriptor closure belongs to a live internal lease. Every touched byte in every using shell needs an unconditional dense write-only definition that strictly precedes the other touches. A same-task alias read, an unordered writer, a guard, an opaque use or a real outer consumer can each defeat eligibility. The explicit write-only spelling for an existing tensor is OUTPUT_EXISTING. Never infer a write-only effect from an INOUT tag or from the operation's name.

The [placement pass](../host/prg/modulo.h) keeps even shells on the original allocation. It maps odd shells to a disjoint retained backing, preserving strides, offsets and the original buffer size. The compiler recomputes conflicts after translation. Reuse of a colour still needs its data edges. The [materializer](../../../a2a3/runtime/host_build_graph/runtime/scheduler/release_executor.cpp) applies the complete descriptor list before publishing visibility. Guarded definitions take conservative per-instance analysis. The ABI requires all accesses to be represented in the declared operands.

## Link and launch

[Archive](../host/prg/archive.cpp) owns an immutable record and stamped side effects for each live definition. The orchestration library assigns fresh handles only after checking exact Config equality. The host also checks the code generation, buffer extents, allocation geometry, control dependencies and address translations. A per-bind key from an old module does not authorize persistent identity. Cold growth and simultaneous extra readers may allocate. Repeated calls within a retained capacity still write state and upload current inputs.

[TemplateLink](../host/prg/templates.h) computes local release tables and interval endpoints. Each shell refers to the local tables using its own relocation and frontier ports. Partially aliased independent bases and guarded versions take the full [interval analysis](../host/prg/liveness.cpp). The opt-in `HBG_VERIFY_ORDER=1` mode expands the actual serialized tables and checks source edges and byte conflicts using the [verifier](../host/prg/verify.cpp). This mode remains outside timing.

At levels 2–4 the frame travels in the same slot-owned publication as the immutable program. Level 1 uses the native definition carrier. Its borrowed queue capacity is accounted separately from PRG workspace. All readers make a checked view of the current image. AICPU [owners](../../../a2a3/runtime/host_build_graph/runtime/scheduler/release_scheduler.cpp) retain separate Cube, Vector and MIX queues with private L0 notifications and per-destination batches. The [terminal path](../../../a2a3/runtime/host_build_graph/runtime/scheduler/release_resolver.cpp) folds a physical owner's completions before the inter-owner reduction. Only one witnessed arrival can bypass the atomic gate. A skipped predicate takes no hardware lane. A cohort occupies exactly its reserved lanes, masks unpublished slots during completion scans, and requires all owners to prepare before the last owner grants launch. Each S writes only its own MMIO registers. The host disables publication of a stale definition section in the separate native launch envelope.

The coordinator can always advance preparation. It owns the visibility frontier, event integration, retirement and cohort epochs. Surplus participants help when permitted and never acquire scheduling cores. The protocol requires eventual hardware completion, scheduling of participating threads and valid memory declarations. Speedup and nonnegative scaling are empirical questions. Consult the tree's hardware admission report before deploying.
