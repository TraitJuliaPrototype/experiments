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
- **Status:** built and checked in part; **stopped by the brief's stop rule** (§5): the member queue, a worklist of the
  same pattern, never ends at a member whose operation's code reaches a deeper member, in a session's code that runs.
  Nothing repaired there. The checks not yet run and the steps left: §9.

## How to run

All on compute nodes (`tools-local/onnode.sh`), from the workspace root:

    bash experiments/implementation/w194/run.sh <label> <julia tree> shapes gates pred tt8 base   # E-619, E-621
    bash experiments/implementation/w194/progs.sh <label> <julia tree> [nsi alt tt8 tt]     # the programs, trimmed
    bash experiments/implementation/w194/images.sh <label> <julia tree>                     # the image question (E-620)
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
- `prog/tt.jl` (gate n121) and `prog/tt8.jl` (p3) are the recursion as trimmed programs; `prog/nsi.jl`, `prog/alt.jl`
  the predicate's C1 and C2 end to end; `pkg/PkgGrow` (gate n120) a package whose `precompile` statements reach three
  growing recursions.
- `predicate.jl` asks `Compiler.follow_named_instance` about chains built by hand (§3); `image_contents.jl` lists what
  `PkgGrow`'s image holds; `pattern/` the probes of §5 (`PROBES`, `SHAPES`, `PLIMIT`).
- **Run every script from a private copy while editing it** (bash reads a script as it runs; an edit broke a run of
  `run.sh`, `logs/first/job-fix-base.out`). `logs/first/` holds the first runs, by earlier versions of the scripts (a
  guard that wrote two streams over each other, a statement script that printed `var"end"`), kept as they are; where a
  number is cited from there, the README says so.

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

## 2. The fix

julia `w194` b56b254372, `Compiler/src/typeinfer.jl`:
- **The chain.** The queue keeps, per method instance it reaches, the instance whose code reached it first
  (`CompilationQueue.reached_by`; `nothing` at a root, `note_reached!` where a code instance's edge or a followed named
  instance is queued). It is a path of the queue's tree, as inference's stack is a path of its calls.
- **The predicate** (`follow_named_instance`), asked where an invoke in the code of instance `n` names instance `m` that
  the queue has not reached:
  - walk the chain from `n` up to the first instance `a` of `m`'s method whose own namer is of `n`'s method: the call's
    edge (`n`'s method to `m`'s) repeats there (`edge_matches_sv` asks the same of inference's stack);
  - none: follow `m`;
  - else follow `m` only where `type_more_complex(m, c, sources)` is false, with `c` the caller's signature in a direct
    recursion (`n`'s method is `m`'s) and else `a`'s, `sources` the comparison's and the caller's signatures, the tuple
    depth `tuple_complexity_limit_depth`: `abstract_call_method`'s comparison;
  - past it the invoke stays unresolved: a trimmed build's verifier names it, a package image leaves it to the session.
- `MAX_NAMED_INSTANCES` and `signature_depth` are gone.
- **The report** `JULIA_NAMED_INSTANCES_REPORT=1`: per queue, "named instances: n, followed f, left unresolved l", and
  each instance left with its namer and the instance it was compared with.
- No rule changes for an invoke that names a code instance, for the JIT's queue, or for a split's branches.

## 3. The predicate's probe table (E-619, p4 to p6)

Each condition of the rule probed where it holds and where it fails; each probe compares what the rule says with what
the code does. "Logs" give the file under `logs/` and a string that finds the line.

**The conditions** (compiler §7.6; `follow_named_instance`), asked of an instance `m` that an invoke in the code of `n`
names:
- C1: no instance of `m`'s method stands on `n`'s chain: follow.
- C2: one stands on it, but the edge from `n`'s method to `m`'s does not repeat there: follow.
- C3: the edge repeats in a direct recursion: follow where `m` is no more complex than `n`, else leave.
- C4: the edge repeats through another method: follow where `m` is no more complex than the instance the edge reached
  before, else leave.
- I: an image follows as a build does (compiler §9): the instances followed are in the image; one left is compiled by
  the session at its first call.

**The predicate itself** (`predicate.jl`: the chain built by hand, the predicate asked): 12 of 12 cases agree with the
rule (`logs/pred-fix.log`: `predicate: 12 of 12 cases agree`).

| Condition | Where it holds | Where it fails |
|---|---|---|
| C1 | `predicate.jl` "C1 holds": follow, follow. End to end: `prog/nsi.jl` trimmed, a `@nospecializeinfer` callee at the call's types: 2 named, 2 followed, 0 verifier errors, the binary prints the session's `3` (`logs/progs-fix.log`: `nsi: build exit 0`) | — (the method on the chain: C2 to C4 decide) |
| C2 | `predicate.jl` two cases (`C2 holds`): follow, follow. End to end: `prog/alt.jl` trimmed, 5 named, 5 followed, 0 errors, the session's `5` (`logs/progs-fix.log`: `alt: build exit 0`); the shape `mutual`'s first steps, 3 named, 2 followed (`logs/shapes-fix.log`: `plain mutual`) | the edge repeats: C3, C4 |
| C3 | `predicate.jl`: `Float32` after `Float64`, a tuple one shorter, `Val{0}` after `Val{2}`: follow, follow (`logs/pred-fix.log`: `C3 holds`) | `predicate.jl`: a tuple one longer, one level deeper, a union one component wider, `Val{3}` after `Val{2}`: leave, leave (`C3 fails`). End to end: the shapes `len`, `len8`, `len64`, `nest`, `ref`, `union`, `val`, plainly and as a trimmed build's queue: each ends, 2 named, 1 followed, 1 left (`logs/shapes-fix.log`: `plain len`, `trim len`, …); `prog/tt8.jl` and `prog/tt.jl` trimmed: the build ends and names the call left (`logs/progs-fix.log`: `tt8: build exit 1`, `unresolved invoke`); gate n121 |
| C4 | `predicate.jl`: as complex as the earlier instance: follow, follow (`C4 holds`) | `predicate.jl`: a tuple one longer: leave, leave (`C4 fails`). End to end: the shape `mutual`, `mutual_g(…, Tuple{Int64, Int64, Float64, Int64})` left, compared with `mutual_g(…, Tuple{Int64, Int64})` (`logs/shapes-fix-pred/plain-mutual.log`: `left: mutual_g`) |
| I | `image_contents.jl` (on `next` no image: its precompile not ended in 120 s, `logs/pred-next.log`: `precompile: time`): after `using PkgGrow`, `tt`'s instances at `Tuple{String}` and `Tuple{String, String}` have code from the image (`logs/pred-fix.log`: `loaded: with code    Tuple{String, String}`); Julia's image has `Tuple{String}` only (`logs/pred-vanilla.log`: `loaded: without code Tuple{String, String}`) | the instance past the bound has no code in the image and is compiled at the call (`logs/pred-fix.log`: `loaded: without code Tuple{String, String, String}`, then `called: with code    Tuple{String, String, String}`); gate n120 |

## 4. The growing recursions and the gates (E-619)

**The shapes** (`probe_shapes.jl`, each under 3 GB and 120 s; `logs/shapes-<tree>.log`, a line per run):

| Shape | vanilla v1.13.2 | `next` 6e824067fa | the fix |
|---|---|---|---|
| `len` (#57873), plainly / trim | ends, 4 instances (`plain len`) | killed at 3 GB in 50 s / 53 s (`plain len     memory`) | ends, 6 instances; 2 named, 1 followed, 1 left |
| `len8` / `len64` | 4 / 4 | 14 / 126 instances | 6 / 6 |
| `nest` / `ref` | 5 / 5 | 13 / 9 | 7 / 6 |
| `union` / `val` | 4 / 4 | not ended in 120 s (`plain union   time`, `plain val     time`) | 5 / 5 |
| `mutual` | 6 | killed at 3 GB in 43 s (`plain mutual  memory`) | 12; 3 named, 2 followed, 1 left |
| `vararg` | 3 | 3 | 3; none named |

The counts are the instances of the shape's methods after `typeinf_ext_toplevel` (`instances of its methods`); the
named counts the report's (`named instances:`). The logs: `logs/shapes-vanilla.log`, `logs/shapes-next.log` (the
clean run; an earlier one, `logs/first/gates-next.log`, holds the same verdicts), `logs/shapes-fix.log`.

**The gates** (`../gates/`), each failing on `next` and passing on the fix:
- `n119_named_recursion_ends`: `Compiler/test/inference.jl`'s #57873 statement read from the file (`stmt57873.jl`), and
  every shape plainly and as a trimmed build's queue, each under 3 GB and 120 s; `len64` leaves no more instances than
  `len8`. The fix: `PASS` (`logs/gates-fix.log`: `PASS n119`); `next`: `FAIL`, the statement killed at 3 GB in 52 s,
  `len`, `union`, `val`, `mutual` killed or timed out (`logs/gates-next.log`: `#57873 statement (memory after 51.8 s`);
  vanilla `PASS` (`logs/first/gates-vanilla.log`: `PASS n119`).
- `n120_named_recursion_image`: `pkg/PkgGrow`'s image written in a depot of its own under 3 GB and 120 s, its functions
  returning Julia's values. The fix `PASS` (2 s); `next` `FAIL`, no image: killed at 3 GB in 35 s in one run
  (`logs/first/gates-next.log`: `PkgGrow: memory`), not ended in 120 s in another (`logs/gates-next.log`:
  `PkgGrow: time`); vanilla `PASS` (`logs/first/gates-vanilla.log`: `PASS n120`).
- `n121_named_recursion_trim`: `prog/tt.jl` as a trimmed build under 6 GB and 600 s: the build ends and the verifier
  names the recursion's call. The fix `PASS` (41 s; `logs/gates-fix.log`: `PASS n121`); `next` `FAIL`, killed at 6 GB in
  185 s and 192 s in two runs (`logs/first/gates-next.log`, `logs/gates-next.log`: `tt.jl: memory`); vanilla `PASS` (3 s;
  `logs/first/gates-vanilla.log`: `PASS n121`).

**A recursion that ends at run time** (`prog/tt8.jl`, p3; `logs/progs-<tree>.log`): vanilla refuses it, the verifier
naming the call at `Tuple{String, String}` (`tt8: build exit 1`); `next` builds it and the binary prints the session's
`0` (`logs/progs-next.log`: `tt8: build exit 0`); the fix refuses it as vanilla does, a step later, at
`Tuple{String, String, String}` (`logs/progs-fix.log`: `tt8: build exit 1`). Open issue 303, with the proposal: compile
the call at the signature inference limited it to.

**`fully_typed` at such a recursion** (`p_fullytyped.jl`, p6): not run (§9).

## 5. The pattern: worklists whose bound assumes a measure grows (E-622)

A worklist whose items each start an inference of their own escapes inference's limit on a recursion, which is a limit
on one inference's stack. Such a worklist ends only where its bound ends it. Each worklist the trait design added or
changed, with its bound (read at julia `w194` b56b254372):

| Worklist | Where | New items from | Bound | A growing recursion through it |
|---|---|---|---|---|
| the build's queue, named instances | `compile!`, `collectinvokes!` | an instance's code, inferred as a root | inference's recursion limit along the queue's chain (this stage) | ends (§4) |
| the queue of function values made by `new` (Julia's own) | `collectinvokes!`'s `invokelatest_queue`, `compileable_specialization_for_call` | a closure's call, inferred as a root | each instance once | the shape `closure` (a closure kept in a field calls the method one tuple deeper): not ended in 120 s, plainly and as a trimmed build's queue, on vanilla, `next` and the fix alike, at about 500 MB (`logs/shapes-vanilla-closure.log`, `logs/shapes-next-closure.log`: `plain closure time`; `logs/pattern-fix.log`) |
| the closed build's rounds | `typeinf_ext_toplevel`, `closed_check` | the members a round's code adds | 16 rounds, then the set saturated: a count | `p_rounds.jl` (a member whose code stores a member one level deeper at a trait's place): the build's check of `main` did not end in 300 s (`logs/pattern-fix.log`: `p_rounds: time`); where it spends the time is not located: the member queue is drained in each round, so the next row is a candidate |
| **the member queue** | `jl_member_queue_drain` (`src/gf.c`), the library's check | a check's inference of the member's operations notes the members its code reaches | one answer per (member type, set) | **does not end:** `p_member.jl` (`use(GW(1))`, the operation of `GW{P}` calls a method at the trait with `GW(w)` in a branch never taken): the library checked `GW^1`, `GW^2`, … `GW^2500` in 90 s on the fix (`logs/pattern-fix-p_member.log`: `check 2500:`; `logs/job-pattern-member-fix.out`: `p_member: time, 90.2 s`), and `GW^1600` in 60 s on `next` (`logs/pattern-next-p_member.log`: `check 1600:`); the call never returns |
| the activation's walk of derived patterns | `membership_bounded_patterns` (`src/gf.c`) | none: the entries in force | each entry once, the entries finite | cannot grow |
| the record's re-reading | `record_decide_check!` (`Compiler/src/callrecord.jl`) | none: the records written | each record once | cannot grow |
| the closed build's re-inference and its callers | `closed_build_reinfer!`, `closed_invalidate_callers!` | the round's noted instances | a fixpoint over the round's code | cannot grow within a round |
| a run-time site's targets in an image | `rtsite_targets` | one method per site | one instance per method | cannot grow |
| the verifier's lift of a "no method" | `verify_lift` | the callers of a code | 1,000 steps: a count | cannot run away |

- **The member queue fails in code that runs: the brief's stop rule.** The stage stops here (§9). The case, the rule
  and a proposal are [open issue 305](../../../writeup/open-issues.md#5-implementation-and-measurements): the queue
  bounds a check's notes as inference bounds a recursion, a member more complex than the member whose check noted it
  left to its first use by dispatch, where the hook checks it when a value of it exists.
- **The queue of function values is Julia's own** (`invokelatest_queue`, vanilla's code): the shape `closure` does not
  end on vanilla either. [Open issue 306](../../../writeup/open-issues.md#5-implementation-and-measurements), with the
  same proposal, useful upstream.
- `p_member.jl`'s trace prints each member's type; its lines are long (the 2,500th is `GW` nested 2,500 times). Count
  with `grep -oE '^  check [0-9]+:'`.

## 6. Base's tests against vanilla (E-621)

`run.sh <tree> base`: each file by `Base.runtests([file]; ncores = 1)` under `timeout` (1,800 s; `next` 600 s), the job
bounded by its memory limit (24 GB; `next` 16 GB). `logs/base-<tree>.log`, a line per file:

| File | vanilla v1.13.2 | `next` 6e824067fa | the fix |
|---|---|---|---|
| `subtype` | 317,568 pass, 43 broken | the same | the same |
| `core` | 7,354,041 pass, 7 broken | the same | the same |
| `ambiguous` | 155 pass, 3 broken | **153 pass, 6 fail, 3 broken** | **153 pass, 6 fail, 3 broken** |
| `worlds` | 161 pass | the same | the same |
| `Compiler/inline` | 358 pass, 4 broken | the same | the same |
| `Compiler/inference` | 1,846 pass, 10 broken, 67 s | its worker killed for memory after 361 s, the job at its 16 GB (`Compiler/inference \| exit 1 \| 361 s`; `logs/sacct-next-base.txt`: `OUT_OF_ME`; open issue 302) | **1,846 pass, 10 broken, 79 s, as on vanilla** |
| `detect_ambiguities(Base)` | 0 | 4 | 4 |

- **`Compiler/inference` passes again, as on vanilla** (`logs/base-fix.log`: `Compiler/inference | exit 0`).
- **`ambiguous` fails on `next` and on the fix alike**, a finding not of this stage: Base's declared traits
  (FT-T1, FT-T2) make four ambiguous pairs: `implements` of `Comparable`, `Arithmetic` and `Equatable` at
  `S<:IntegerLike` against `S<:FloatLike`, and `Core.Dynamic{X}(w::Core.Compiled)` against the refusal of a box of
  `ConvertsTo` (`logs/base-fix-ambiguous.log`: `Evaluated:`). [Open issue 304](../../../writeup/open-issues.md#5-implementation-and-measurements).

## 7. The checks (E-620, E-623)

| Check | On the fix (julia `w194` b56b254372, TraitWorld 929d206) | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103 pass; X14, Y6, Z9, N13, N14 the expected failures | `logs/check-fix.log`: `rows: 98 of 103` |
| the library's 26 files | 26 passed | `logs/check-fix.log`: `files: 26 passed` |
| every gate in force (154) | 153 of 154, `n75_load_compiles` failing as on `next` (open issue 289) | `logs/check-fix.log`: `gates: 153 passed, 1 failed` |
| the 9 stage gates | 9 of 9 | `logs/check-fix.log`: `stage gates: 9 passed` |
| the stage's n119 to n121 | pass; each fails on `next` (§4) | `logs/gates-fix.log`: `PASS n12`; `logs/check-fix.log`: `the stage's gates` |
| the four trimmed builds | 0 errors each; every output equal to the session's, PNGs equal: table 4,876,840 bytes, report 7,500,848, plot 7,113,904, ODE 6,797,704 | `logs/m-builds-fix.log`: `errors 0` |
| the same with the build's report, on the fix and on `next` in one hour (E-620) | each build's rounds, members, instances and verifier's output equal on both trees: table 1,093 instances, report 1,335, plot 1,148, ODE 1,303; the ODE build's report has 3 flows more on the fix (the sites of `BoundsError`'s and `InexactError`'s constructors at the call's types, 208 types forgotten against 207), the same in two runs per tree; its outputs and binary are equal; sizes within 2.3 KB of `next`'s | `logs/build/w166c-m-{fixr,nextr,fixr2,nextr2}-*.build.log`: `closed build:`, `instances 1`; `logs/m-builds-fixr.log`, `logs/m-builds-nextr.log` |
| the instances the queue follows by name (E-620) | table 2 named, 2 followed; report 4, 4; plot 4, 4; ODE 21, 21; none left | `logs/build/w166c-m-fixr-*.build.log`: `named instances:` |
| `csvdf` (W-191) | 0 errors; 4 rounds, 401 types forgotten, 1,924 flows, 8,363 instances on both trees; 3 named, 3 followed, none left; the binary's output equal to the session's on both | `logs/csvdf-fix.log`, `logs/csvdf-next.log`: `instances 8363`, `named instances` |
| package images (the image question, E-620) | the images of TraitWorld, TraitDifferentialEquations, TraitTables and TraitCSV name no instance by invoke; the control `pkg/PkgGrow`: 7 named, 4 followed, 3 left (`tt`, `mutual_g`, `grow` past the bound) | `logs/images-fix.log`: `PkgGrow: named 7` |
| the ODE port's suite, the forks' session check, NetworkDynamics' subset | not run (§9) | — |

- **What W-191 needed is kept:** the demonstrators' and `csvdf`'s builds follow every instance they name, and none is
  left (`named instances: … left unresolved 0`).
- **The builds name few instances:** 2 to 21 for the four, 3 for `csvdf`. Which kinds they are (a body inlined from an
  image, a call at its own types, a split's branch) was not classified.

## 8. Choices (mine)

- **The comparison as `abstract_call_method`'s,** with its repeated-edge test (`edge_matches_sv`): the queue stops a step
  after inference limited a recursion, not at the first step that grows. Without the edge test a split's branch at a
  member more complex than its caller's set would be compared and could be left (a set's box against a member's type is
  "more complex" by `type_more_complex`).
- **The chain is the queue's tree, by first discovery,** not every path: an instance reached by two paths is bounded
  along the one it was reached by first, as inference bounds a call along the stack it is on.
- **No count as a backstop.** The bound is inference's; a count would cut a split again (the reason 7313196285 dropped
  the count).
- **Past the bound the invoke stays unresolved,** as in Julia: the verifier names it in a trimmed build, and an image
  leaves it to the session. Compiling the call at the signature inference limited it to (one instance for every later
  step) is open issue 303's proposal, not built: it rewrites an invoke in the code the build emits.
- **Images follow named instances within the bound, as a build does** (compiler §9, facts §12; the decision log):
  it is the rule `next` had for every native output; it changes what an image keeps only at a recursion over growing
  types, where on `next` no image was written. The demonstrators' packages' images name no instance (§7), so they keep
  what they kept.
- **The report** `JULIA_NAMED_INSTANCES_REPORT` is a setting of the queue, as `JULIA_CLOSED_BUILD_REPORT` is of a closed
  build.

## 9. Stopped by the stop rule; the next steps

**Why:** the brief's stop rule, "a worklist of the pattern in step 3 is found failing in code that runs". The member
queue (§5, open issue 305) never ends at `p_member.jl`'s `use(GW(1))`, on `next` and on the fix alike. Nothing was
repaired there. The fix of C-194 is independent of it, built and checked as above.

**Not done, in order:**
1. The suites of the fix: `bash experiments/implementation/w194/suites.sh fix` on a compute node
   (`tools-local/onnode.sh -c 16 -m 64G -t 4:00:00 --`): the ODE port's suite, the forks' session check,
   NetworkDynamics' subset (two known failures).
2. `p_fullytyped.jl` (E-619, p6): `fully_typed` at `prog/tt8.jl` and `prog/tt.jl` on the fix, with the library in
   `wt/w194-depot`: whether the session's check answers as the build does (it refuses both).
3. Where `p_rounds.jl` spends its time (open issue 305 names the member queue as the candidate).
4. The Opus review, then the merge: C-194 retired and open issue 302 closed in one commit (the row to the ledger,
   `state.md`'s Base tests row, compiler §7.6's status line naming gates n119 to n121), gates n119 to n121 into the
   gates in force (157), Julia's changes row 334.

## The runs

| Date | Run | Build | Result |
|---|---|---|---|
| 2026-12-19 | the shapes, gates n119 to n121, `tt8` | vanilla, `next` 6e824067fa | the gates pass on vanilla and fail on `next` (`logs/first/`, the first versions of the scripts; the clean runs `logs/shapes-*.log`) |
| 2026-12-19 | the build of the fix | julia `w194` b56b254372 | `BUILD EXIT 0` (`wt/w194-julia/tw-build.log`) |
| 2026-12-19 | the shapes, gates, the predicate's table, `tt8`, the programs | the fix | §3, §4 |
| 2026-12-19 | Base's tests | vanilla, `next`, the fix | §6 |
| 2026-12-19 | the corpus, the library, every gate, the four builds (twice with the report, on the fix and on `next`), `csvdf`, the images | the fix; `next` for the builds and `csvdf` | §7 |
| 2026-12-19 | the pattern's probes | the fix; `next` and vanilla for `closure` and `p_member` | §5: stopped |

## 10. After the Opus review (the main session)

- **The suites** ran after the stop (`logs/suites-fix.log`, julia `w194` b56b254372, TraitWorld 929d206): the ODE port's suite passes (`tde | exit 0`), the forks' session check passes (`check_session: pass`), NetworkDynamics' subset fails only its two known tests (`logs/nd-fix.log`: `diffusion_test.jl pass=108 fail=1 error=1`). §7 and §9's "not run" are superseded by this line.
- **`p_rounds.jl`** is the member queue, open issue 305 (the review's E-625, `../w194-review/`).
- **§8's image decision** changes what an image keeps also where a growing recursion ends (the review's F1: `len8` 6 named instances against `next`'s 14, `len64` 6 against 126), and touches plain packages' images and the system image (facts §13.1; the decision row).
- **The ODE build's three extra flows** do not come from the build's queue: it names 21 instances in four queues and follows all of them on both trees (the review's F4); their source is not located.
- **n121** passes on open issue 303's refusal (its header says so).
