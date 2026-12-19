# W-194: a build's queue that ends at every recursion (compiler C-194, open issue 302; E-619 to E-623)

The priority stage for [compiler C-194](../../../writeup/reference/compiler.md#deviations) and
[open issue 302](../../../writeup/open-issues.md#5-implementation-and-measurements), located by
[the Opus review of stage c192](../../../writeup/reviews/2026-12-19-c192.md) §2 (E-618).

- **The defect:** the queue that every native output runs (`compile!`: a package image, the system image, a trimmed
  build) follows an invoke that names its method instance, not its code. `next` bounded a method's named instances by
  four distinct depths of their signatures. A recursion that grows a tuple's length keeps one depth, so the queue never
  ended: `Compiler/test/inference.jl:6620` (JuliaLang/julia#57873) grew past 10 GB, and a package whose `precompile`
  reaches such a recursion never got its image.
- **The fix** (julia `w194`): the queue follows a named instance as inference follows a recursion (§2).
- **Status:** (filled in below)

## How to run

All on compute nodes (`tools-local/onnode.sh`), from the workspace root:

    bash experiments/implementation/w194/run.sh <label> <julia tree> shapes gates tt8 base   # E-619, E-621
    bash experiments/implementation/w194/pattern/run.sh <label> <julia tree>                # E-622 (DEPOT, LIB)
    bash experiments/implementation/w194/mbuilds.sh <label>                                 # the four trimmed builds (JT)
    bash experiments/implementation/w194/csvdf.sh <label>                                   # csvdf (W-191) (JT)
    bash experiments/implementation/w194/check.sh <label> corpus lib all 'wt:n1{19,20,21}_*'  # E-623 (JT, DEPOT)
    bash experiments/implementation/w194/suites.sh <label> [tde forks nd]                   # E-623 (JT)

- The julia tree defaults to `wt/w194-julia`; `JT=julia-next` is the base (`next` 6e824067fa). Depots `wt/w194-depot*`.
- `guard.jl` runs a command in a process group of its own under a memory limit and a time limit (the group's resident
  set, polled every 0.2 s). Every probe and gate that can loop runs under it.
- `shapes.jl` holds the growing recursions; `probe_shapes.jl` runs each plainly and as a trimmed build's queue, with the
  queue's report (`JULIA_NAMED_INSTANCES_REPORT=1`, the fix only).
- `stmt57873.jl` evaluates the statement of `Compiler/test/inference.jl` that compiles #57873's recursion, read from the
  file (the test module's expressions that name `tt57873`).
- `prog/tt.jl` (gate n121) and `prog/tt8.jl` (p3) are the recursion as trimmed programs; `pkg/PkgGrow` (gate n120) a
  package whose `precompile` statements reach three growing recursions.

## 1. What the queue follows, and what the bound was for

**The queue.** `compile!` (`Compiler/src/typeinfer.jl`) runs for every native output: `jl_create_native` calls
`compile_and_emit_native`, which calls `typeinf_ext_toplevel(methods, worlds, trim, external_linkage)`. So a package
image (the store's images among them, written by `compilecache`), the system image and a trimmed build all run it, and
so does the build's check in a session (`closed_check`). The JIT's queue (`add_codeinsts_to_jit!`) follows no named
instance.

**What it follows by name** (`collectinvokes!`, `instances = true`): an `:invoke` whose target is a `MethodInstance`,
not a `CodeInstance`. Inference leaves the instance where it has no code for it:
- a body inlined from an image's cache, where code instances are stored as their method instances (julia 381cc8b953,
  W-142: Base's `repeat(::Char, ::Int)` in a trimmed build);
- a call that inference limited (a recursion over growing types): `compileable_specialization` names the instance at
  the call's types, which inference never inferred;
- a closed build's call at its own argument types where inference inferred a wider instance (compiler §7.6: a
  `@nospecializeinfer` method, a function or a type passed on), and a split's branch at a member's type (W-191: a
  reader's split over 28 cell types in `csvdf`).

Vanilla Julia follows no such invoke: a trimmed build reports it unresolved, a package image leaves it to the session's
compiler at its first call.

**The bound's history** (julia `next`):
- 381cc8b953 followed every named instance; `Compiler/test/inference.jl` hung at #57873's case.
- 42681be784 bounded a method's named instances to four; past them the invoke stayed unresolved.
- 7313196285 (W-191, Julia's changes row 265) counted four distinct depths of the signatures instead, so that a split's
  branches, one instance per member at one depth, are all compiled: with four instances `csvdf` compiled 4 of its 28.
  Its premise, "a recursion over growing types names a deeper instance at each step" (compiler §7.6), fails where a
  recursion grows a tuple's length: depth 2 at every length (E-618).
