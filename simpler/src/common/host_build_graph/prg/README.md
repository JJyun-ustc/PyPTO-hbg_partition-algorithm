# Predicated release graphs

The existing graph submission API is unchanged. On the A2/A3 onboard HBG path the environment variable `HBG_OPT_LEVEL` selects one plan for an entire bind. Unset or 0 uses the original resolver. A submission without graphs uses the original resolver at every level. A malformed optimized recording rejects the bind. Never retry partially dispatched work as a fresh execution.

|Level|Added behavior|
|---|---|
|1|Bounded definitions and run storage, linked reader images, singleton release groups, one physical owner per complete cluster. Graph dependents keep full joins.|
|2|Per-byte conflict frontiers, reduction of redundant predecessors, capacity-bounded groups, word dispatch and immediate false-predicate completion.|
|3|Device exposure estimator and demand-driven materialization permits for surplus workers.|

## Caller contract

Selecting an optimized level is an assertion by the submitting application. Use the default for unreviewed programs.

* Supply initialized live-in values and keep entry tensors allocated and exclusive until the worker completes. Device addresses are single-mapped within the run. No two distinct virtual ranges may alias through a second mapping. A writer identifier describes order and can differ from the storage creator. No graph-private storage may escape its invocation.
* All effects must fit the declared tensor views. Include writes through aliases and all indirect indices. A kernel may use a monotonically smaller dynamic footprint. A manual scope, `manual_dep` or `NO_DEP` asserts that the original within-shell order correctly implements any overlapping cooperative work, including atomic reductions and explicit disjoint tiles. No such exemption crosses a shell. Empty views carry no implicit effects.
* A conditional store either preserves initialized values on a skip, or every read is covered by an executed store with an identical, stable guard. The original orchestration must define all unconditional reads. The linker checks guarded consumption and the predicate operand itself. The device evaluates predicates after completion visibility on every invocation. Only native completion mechanisms backed by the active sink are supported. Undeclared external work and callbacks that require future, blocked releases are outside the contract.
* Do not change process environment or unload registered code during a bind. Cache hits require a complete comparison under the live callable generation. A digest is only an index. A change in addresses, aliases or control metadata can trigger relinking within retained capacity. First use, larger footprints and additional simultaneous live slots can grow the host pools.

## Ownership

`host/prg/archive.cpp` links fresh boundary arguments to the definition image. `host/prg/liveness.cpp` uses element-to-byte relocation and a per-fragment antichain. `host/prg/compiler.cpp` lowers the resulting predecessors and a hardware description to a relocatable program. `host/prg/verify.cpp` checks reverse adjacency and routing and can independently recompute closure with `HBG_VERIFY_ORDER=1`. Use this for admission tests, outside timing runs.

The AICPU resolver owns counters, joins, visibility and commands. Each scheduler is the only writer of its cores and receives one ordered queue. Materializers own claimed invocation storage until release publication. The original ED path never publishes a PRG task. A synchronous cohort drains previous work, prepares all payloads, authorizes one epoch and waits for every scheduler to signal sent. C++ release/acquire orders the software queues. GM and MMIO still require the platform barriers.

The binary format, temporary storage layout and counters are shared between the host and device. Build them together. Verify the discovered stream limits and actual firmware configuration before using results from another deployment.
