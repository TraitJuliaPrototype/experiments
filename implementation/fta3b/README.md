# FT-A3 (b): S3, S4 and `fully_typed`'s root causes from the record (W-192, move 3 step (b))

Step (b) of [move 3's design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) (§3, §4, §9), with its two
preconditions from [the Opus review of (e) and (a)](../../../writeup/reviews/2026-12-19-fta3a.md): S3 ("settled below"
per strongly connected component of records) and S4 (a constant's frame without a record read by its code's bits; compiler
C-188). By one Opus agent, no further agent. The registry's E-599, E-600, E-601.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `fta3b` | `next` 61c6ba31b3 | `wt/fta3b-julia` (seeded from `julia-next` by `wt/fta3b-seed.sh`; `seedcheck.sh --fix`: 17 manifests fixed) |
| TraitWorld | `fta3b` | `unified` a1892da | `wt/fta3b-tw` |
| TraitDifferentialEquations | — (no change) | `unified` 21797a5 | `wt/fta3b-tde` (detached; its `Project.toml` names `../fta3b-tw`, not committed) |
| experiments | `fta3b` | `main` 09cd3dca | `wt/fta3b-exp` (this directory; gates `n108`, `n109`, `n110`) |
| writeup | `fta3b-writeup` | `main` 12598a1 | `wt/fta3b-writeup` |

## How to run

On a compute node, from the workspace root (`tools-local/onnode.sh`, QoS standby), as step (a)'s scripts (`../fta3a/`),
with the stage's trees:

```
tools-local/onnode.sh -c 8 -t 3:00:00 -- bash <this>/check.sh <label> corpus lib all 'wt:n10[89]_*' 'wt:n110_*'
DEPOT=wt/fta3b-depot-shadow tools-local/onnode.sh -c 4 -m 32G -t 3:00:00 -- bash <this>/shadow.sh <label> cprows session rows tablecore
DEPOT=wt/fta3b-depot-shadow-ode tools-local/onnode.sh -c 4 -m 48G -t 3:00:00 -- bash <this>/shadow.sh <label> odecore
SHADOW=1 tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/check.sh <label> 'n9_*' 'n74_*' 'n8[345]_*' 'n95_*' 'n101_*'
julia --startup-file=no <this>/s3order.jl                                        # E-599
julia --startup-file=no --project=<the library> <this>/reports.jl                # E-601
tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/m-builds.sh <label>
tools-local/onnode.sh -c 16 -t 4:00:00 -- bash <this>/suites.sh <label> [tde forks nd mbuilds]
bash <this>/summarize.sh logs/shadow-*-<label>.log
python3 <this>/reader12class.py logs/shadow-{cprows,rows,session}-s<n>.log logs/shadow-g<n>.log [-v]   # reader 12's lines by class
bash <this>/final.sh <label>                                                     # the merge candidate, from the login node
```

`wt:<pattern>` runs the stage's own gates (this worktree's `gates/`), which the workspace's `run_all.sh` does not see.
Each writes `logs/<what>-<label>.log`; a preempted job is run again with the same label.

## 1. S3: "settled below" per strongly connected component (julia `Compiler/src/callrecord.jl`)

- **The rule.** A record's answer is the greatest over its reach of each record's own part: a row not settled, or a
  target whose code's bits say a fault lies there, makes it *not settled*; a target with no code yet (a recursion
  cycle's member inference has not finished, a match inference did not reach) makes it *not known*, which is not settled;
  else *settled* (`SB_SETTLED < SB_UNKNOWN < SB_NOT`). So it is decided per strongly connected component of the records'
  targets (Tarjan's walk, iterative: `settled_below(sb, rec)`, `SBWalk`): every member of a cycle of calls gets one
  answer, whatever record the first question was about. A record whose own part is not settled ends its walk there (an
  answer that absorbs everything above it).
- **The memo is out of the record** (`CallRecord` has no `settled` field; its fields are all `const`): the answers of
  one process of questions are a `SettledBelow`, made per record written (`write_call_record!`), and a check's own
  (`ClosedCheck.below`) keeps, for the round, only the answers no target without code took part in, which no later code
  changes within the round; it is emptied at each round and at the check's end. So an image keeps only what the record
  states.
- **Where it decides:** the marking of a call into which constants propagated (read at its constant's frame, at both, or
  at its instance; compiler §2.7). Readers 1 and 4 in shadow read the rows' kinds and targets, not the answer.

## 2. S4: a constant's frame without a record, read by its code's bits (closes compiler C-188)

- In a session only frames of a method in a fully typed mode carry a record, so Base's constant frames (`ntuple(f, 3)`,
  `setproperty!` at a constant name) have none. Such a frame is now read by its code's bits (`frame_settled` already
  computed them): the row's target is `FrameBits(instance, effects)`, `below` the frame's bits, and the call is marked to
  be inlined where the frame is settled and the instance is not; read at both (the instance and the frame's bits) where
  neither is (`row_targets!`).
- Gate `n108_call_record` (4) flipped: `cp2_108`'s row is marked, its target the frame's bits, nothing left to dispatch
  below it.

## 3. Step (b): `fully_typed`'s session sites and root causes from the record (TraitWorld `src/fullytyped.jl`)

- **The query** (`_record_sites`, the design's §3, reader 12): from the record of the entry's code compiled by facts,
  else one made on demand and checked against the session's code of the same policy (B10), down each settled call whose
  `below` says a fault lies in the code it reaches, to each call left to run time on a path that returns (`CR_RTSITE`,
  `CR_DYNAMIC`): a site, keyed by its place in the code as written (instance, statement). Its kind from the row's callee
  (an unknown function value, a splat, a call in the latest world, else a dispatch); its call at the types the row keeps;
  its root cause the origin of its function value or of its first argument of an abstract type, in the code's own terms
  (`_origin_text`): an argument, a global, a joined variable with its types, a field's declared type, a container's
  element type, an operation's declared result, a call dispatched when it runs, a new value, or a call's result followed
  into the callee's record (through up to three callees). The entry's abstract result: the origin of the first value its
  code returns of an abstract type (the record's `result`). At most 400 records are read (`complete`, `unread`).
- **The report** (`fully_typed_by_type`, `_build_sites`): the build's own check gives the verdict and the faults, as
  before; each fault is reported at the session's site for the same call or the nearest call above it in the check's
  chain of callers, by the place in the code as written of each frame of each statement's inlining scope
  (`_written_frames`, `_chain_places`), not by file and line; a call with no such site as the build names it. The
  session's sites no fault names are the calls a build resolves and a session leaves to run time (T-202: the record's
  rule is the code's bits' rule, so a lookup that does not cover its call is a site; where every match is a case the
  code compiles the cases and `MethodError` and dispatches nothing, which that rule miscounts: open issue 294).
- **Pirates** (`_pirate_sites`): the dispatch edges of the code the build's check made (compiler §3.1, read through
  `ForwardToBackedgeIterator`), at a method neither owned nor Julia's whose definer holds no stake in the call's
  signature; named at the line of the row whose targets reach it, else at the caller's method (a call folded to a
  constant reaches nothing). A membership's method (`Core.implements`) is none: no call selects it, and the membership's
  declarer is its own rule's (TraitWorld 386e514; E-601 found `verify_main` naming the library's `Dynamic{Z}` membership in
  `Callable` as a pirate).
- **A call's result followed into its callee:** where every target of the call's row names one instance (a call read
  at both its instance and its constant's frame), that instance's record (TraitWorld 96a41bb; before it the chain stopped
  at "`ODEProblem` returns Any" and at corpus row Z1's "`g_z1` returns Any").
- **What the record keeps for it** (julia 0b58fe1504, 33b6b999d7, 7a4553cdfb): the origin of each value the code returns
  whose type is not concrete (`CallRecord.result`), a joined variable's types and the function of the call that made a
  value (in the origin's tuple); a field read by Base's `getproperty` (`x.f`) named as a field (step (a)'s origin
  compared the compiler's own `getproperty`, which is `getfield`, so every `x.f` was a call's result); a variable's origin
  its reaching definitions over the frame's blocks (step (a) took every assignment of the variable across blocks: the
  convert of a declared result, `f(x::Int)::Int = g_z1(…)`, read its own result as a second definition); a record made on
  demand checked against the session's code at the policy it was inferred at (step (a) compared a plain method's
  on-demand record by facts with its plain code, so refused it: `deeper(::Holder)`).
- **Removed:** the session walk's sites, root causes, result cause and pirates (`_site`, `_origin`, `_return_cause`,
  `_lineof`, `_note_pirate!`, the sites and pirates of `_scan!`), the join by file and line, reader 12's shadow. What is
  left of the walk reads `verify_main`'s targets alone (`_verify_walk`, `_scan_targets!`; open issue 291, §5 below).

## 4. E-599: "settled below" and the order of the questions (`s3order.jl`)

Nine program checks (the review's case, a cycle of two records whose first has a later call left to dispatch; CP1, CP2,
CP4; Base's `sort!`, `string`, `Dict`, `join`, `sprint(show, ::Tuple)`), every record of each asked forwards and
backwards over the check's records, one memo per order. julia `fta3b` 0b58fe1504 (`logs/s3order-b1.log`) and `next`
61c6ba31b3 (`logs/s3order-base.log`, step (a)'s marking); one thread.

| Checks | Records | Rows | Step (a)'s memo: records whose answer depends on the order | The components' rule: the same | The memo settled where the rule is not | Not known (a target with no code) | Marked to be inlined | Read at both |
|---|---|---|---|---|---|---|---|---|
| the nine | 5,408 | 23,815 | **1** (the cycle: `b` settled asked after `a`, not asked first) | **0** | 18 (the cycle's `b`; 17 records of `Dict`'s check that reach a target with no code) | 17 | 105 (105 on `next`) | 48 (37 on `next`: `Dict`'s check 47 against 36) |

- In Base's code the order never changed an answer: a cycle's member decided settled before a later part of the cycle
  is found not settled is rare; the 17 records of `Dict`'s check that the memo called settled reach a target with no code
  (a match inference did not reach), which the rule reads as not known.
- Gate `n109_settled_below` holds the cycle (both members not settled in either order; the memo's answer differs), every
  record of the check forwards and backwards, the check's own memo alike, a target with no code not settled, and no memo
  field in the record.

## 5. `verify_main`: its targets still the walk's (open issue 291)

- `verify_main` shared the session walk with `fully_typed`. Its holes and pirates now are `fully_typed`'s (the build's
  check, the record's root causes, the check's edges). Its `targets` and `entrypoints` are not on the record: an
  operation's call, a `Callable`'s call and a wrapper's call are settled rows, which keep no callee and no types, so the
  record cannot name their members; and the build's own check, which holds the members by its splits, gives other
  targets and fewer entry points (`logs/vmprobe-b1.log`: `double(::Float64)` is reached by the box's call method's fact,
  `compiled_for` is compiled once at `Shape2`). Read from the check, the report would change; so the walk is kept for
  `verify_main`'s targets alone (`_verify_walk`, `_scan_targets!`: no sites, no root causes, no pirates), and the change is
  open issue 291 for the main session (mine).

## 6. The runs

| Run | Trees | What | Result | Log |
|---|---|---|---|---|
| `b1` | julia 0b58fe1504, TraitWorld 6c0c01b | gates n108, n109 (the stage's), E-599 | n108, n109 pass; n110 failed on the gate's own sum (fixed: 6.0) | `logs/quick-b1.log`, `logs/s3order-b1.log` |
| `c1` | julia 0b58fe1504, TraitWorld 6c0c01b | the corpus, the library's 26 files, every gate | the corpus 98 of 103 (X14, Y6, Z9, N13, N14 expected); 26 files pass; the gates 142 of 144: the workspace's n108 (its C-188 expected failure, which S4 flips: the stage's own n108 passes) and n75 (open issue 289) | `logs/check-c1.log`, `logs/c1.out` |
| `s1`, `g1` | the same | the shadow log over the comparison set | reader 4: `ODECore` as E-598 (1 in I1's direction, the asserted result); the gates' program checks **2 in I1's direction** (`convert` below `setproperty!`, gate n74), read then as a limited frame read by its bits (33b6b999d7; it did not remove them, §7) | `logs/shadow-*-s1.log`, `logs/shadow-g1.log` |
| `b2` | julia 7a4553cdfb, TraitWorld 6c0c01b | n108, n109, n110 (flipped), E-599, the probe of `verify_main` | n108, n109 pass; n110 fails as it must before the switch; E-599 as `b1` | `logs/quick-b2.log`, `logs/s3order-b2.log`, `logs/vmprobe-b2.log` |
| `s2`, `g2` | the same | the shadow log over the comparison set | reader 4 as `s1`, `g1`: **gate n74's 2 lines in I1's direction stand** (§7); reader 12's 185 lines (§9) | `logs/shadow-*-s2.log`, `logs/shadow-g2.log`, `logs/check-g2.log` |
| probes | julia 7a4553cdfb and `next` 61c6ba31b3 | gate n74's lines (`debug/n74i1*.jl`, `debug/n74pad.jl`), row Z1 (`debug/z1.jl`), Base's `_copyto_impl!` (`debug/copyto.jl`) | §7, §8, §9 | `logs/debug-*.log` |
| `B2` | julia 7a4553cdfb, TraitWorld 40fa3b7 (the switch) | E-601's reports | §10: one regression (a membership's method named as a pirate), fixed (386e514) | `logs/reports-B2.log` |
| `b3` | julia 85af4bf40d, TraitWorld 96a41bb | as `b2` | as `b2` | `logs/quick-b3.log`, `logs/s3order-b3.log`, `logs/vmprobe-b3.log` |
| `s3`, `g3` | the same | the shadow log over the comparison set | **no line in I1's direction but `ODECore`'s asserted result** (open issue 287); reader 12's 182 lines each of a named class (§9) | `logs/shadow-*-s3.log`, `logs/shadow-g3.log`, `logs/check-g3.log` |
| `2` | julia 85af4bf40d, TraitWorld 386e514 (the switch) | the merge candidate (`final.sh 2`): §11 | §11 | `logs/c2.out`, `logs/check-c2.log`, `logs/m-builds-2.log`, `logs/reports-2.log`, `logs/suites-2.log` |
| `c3`, `b4`, `reports-3` | julia 2f63aac852, TraitWorld 59fb616 | the corpus, the library's files, the gates reading `fully_typed`, the stage's gates, E-599, E-601 | all pass (§12) | `logs/c3.out`, `logs/check-c3.log`, `logs/quick-b4.log`, `logs/reports-3.log` |

**Reader 4 on `s3`, `g3`** (every record of a check's reach, unpruned, keyed by frame, statement and callee; julia
85af4bf40d, TraitWorld 96a41bb, one thread, one run each):

| Case | Checks | Verifier | Record | Both | **Verifier alone (I1)** | Record alone |
|---|---|---|---|---|---|---|
| the corpus, 103 rows: package checks; programs' checks | 133; 64 | 44; 40 | 44; 40 | 44; 40 | **0; 0** | 0; 0 |
| CP1 to CP4: package, program | 4; 4 | 2; 0 | 2; 0 | 2; 0 | **0** | 0 |
| `RT12`, `RT12b` | 2 | 6 | 9 | 6 | **0** | 3 (a set by use, rule 9) |
| `TableCore` | 7 | 3 | 3 | 3 | **0** | 0 |
| `ODECore` | 43 | 1,047 | 5,886 | 1,046 | **1**: the asserted result (open issue 287) | 4,840: 4,751 past a row left to dispatch (open issue 286), 89 in frames the build has |
| gates n9, n74, n83 to n85, n95, n101: package; programs' checks | 61; 20 | 17; 7 | 22; 49 | 17; 7 | **0; 0** (`g2`: 0; **2**) | 5; 42 |

Reader 5 as E-598: 49 of 49, 25 of 25, 2,131 of 2,131, the gates 102 of 102. `ODECore`'s targets with no record: 241, as
on step (a)'s `s7` (`s2`: 243, the two of §7).

## 7. Gate n74's two lines in I1's direction: a code instance with no code read as a target without a record

- **The case** (`g1`, `g2`; the program check of the ODE program with callbacks, `w158/port/apps/ode_cb.jl`): the
  verifier names two "no method" faults in Base's `convert(::Type{Union{Nothing, Tsit5Steps{Float64}}}, ::Bool)` and
  `(…, ::Float64)` (`some.jl:35`, counted, not refused), which the record's reach does not contain. Step (a)'s `g7` on
  `next` had none: the check there names no fault in this program.
- **The chain** (`debug/n74i1.jl`, `n74i1b.jl`; `logs/debug-n74i1*-b2.log`): `tsit5_advance!` inlines `_sync_out!`, whose
  call `setproperty!(view, :u_modified, true)` the build compiles as an `invoke` of the *instance*
  `setproperty!(::Dynamic{StepView}, ::Symbol, ::Bool)`, whose code reaches the `convert` at the field types' union. On this
  build the check's inference limited both the call's constant's frame and the instance's inference from `_sync_out!`: the
  frame has no record, so the row is read at its instance (33b6b999d7's rule, right), and the instance's target is the
  code instance of the limited inference: no code, rettype `Any`, `analysis_results` the empty sentinel, not `nothing`.
  `is_edge_only` asked for `nothing`, so the target was a code instance *with* code and without a record: read by its
  (empty) bits, its record "missing", the instance's code (which the build's queue compiles, record and all) not in the
  reach. On `next` the frame was not limited, the row read at the frame (marked to be inlined, `below` 0) and the build
  inlined it: no fault.
- **The rule:** a code instance that holds no code and no record stands for its instance, which the caller's code
  invokes (compiler §3.4; julia 85af4bf40d): `is_edge_only` asks for no record and no code, not for `analysis_results ===
  nothing`. `g3`: the gates' program checks 7 of 7, none in I1's direction; `ODECore`'s targets with no record back to 241.
- **That the check limits the frame is the build's, not the stage's source's** (open issue 292). On the stage's build of
  7a4553cdfb it holds with the record off in the check (`REC=none`, `logs/debug-n74rec-*.log`), with step (a)'s
  TraitWorld and TraitDifferentialEquations (`logs/debug-n74i1-b2-twA.log`), and with up to 100,000 objects allocated
  before the check (`logs/debug-n74pad-*.log`; these objects are of a size class of their own, so they do not move the
  check's). The review's E-602 (`../fta3b-review/`): 0 faults on three builds of `next` 61c6ba31b3 and on the stage's
  head 2f63aac852 built again, with the record on and off, with either library and with 12 fresh package images; the
  commits from 7a4553cdfb to 2f63aac852 change only code that runs where a record is written or read. So two builds of
  one source infer the program differently: the check's verdict depends on the build, on `next` as on the stage. A
  candidate (the review's): an order fixed by type hashes, which change with Base's build id. The consequence on a build
  that limits the frame: one call compiled as an invoke of the instance (with Base's `convert` "no method", counted)
  where another inlines the constant's frame.

## 8. E-599 on `b2`, `b3`

The order test as on `b1` (§4), unchanged by 33b6b999d7, 7a4553cdfb and 85af4bf40d: 5,408 records, 23,815 rows; step
(a)'s memo 1 record whose answer depends on the order, the components' rule **0**; marked to be inlined 105, read at both
48 (`logs/s3order-b2.log`, `logs/s3order-b3.log`).

## 9. Reader 12 against the record: the switch's condition (E-600)

The walk's sites against the record's query, keyed by the call's place in the code as written (`reader12class.py` over
`logs/shadow-{cprows,rows,session}-s3.log`, `logs/shadow-g3.log`; 98 entries): the walk 164 sites, the record 166, both 77,
root causes alike 71 of 77 (`s2`, `g2`: 68; the three of class C4 followed since 96a41bb). Every other line is of a class
the design names, or the record's answer is the right one by its rule:

| Class | Lines | Where | Why the record's answer is right |
|---|---|---|---|
| **The walk alone** | **87** | | |
| W1 a constant's frame | 64 | CP1 2, CP2 58, CP4 1 (the instances of `pick1`, `ntuple(f, ::Int64)`, `setproperty!(::M4, ::Symbol, …)`); TraitMakie's `refresh!` 3 (`setproperty!` at a constant name) | §2.3: the call is read at its constant's frame, settled, which the code inlines (E-606 P7: 62 of 62 marked calls inlined); the walk reads the instance |
| W2 builtins | 10 | `!==` at two arguments (`peek`, `open_flags`, `_growend_internal!`) 9, `UnionAll` at a `TypeVar` (`collect`) 1 | rule 2: the optimizer makes them builtins; the walk reads the call before |
| W3 a `Callable`'s call | 2 | gate n84's `mymap` (`f(x)` at `Dynamic{Callable{…}}`) | §2.1: settled, the box's call; the walk reads an unknown function value |
| W4 one covering case | 10 | corpus row N6 6 (`Expr(…)`, `Num(…)` in a plain package's `+`, `-`, `*`); `findnext`'s `Fix2` 1; a `Generator`'s closure 1; `ODEProblem`'s forwarder's call of its kept form 2 | rule 4: a concrete callee value or a type's constructor, its lookup covered by one case; the walk, reading its own inference by facts, takes the call as dispatched |
| W5 an instance no code compiles | 1 | `ODECore._names(::Union{Compiled{<:IndexProvider{K}}, Dynamic{…}}) where K` | rule 8: a call reaches what the code compiles through it; the walk reads a signature with a free variable |
| **The record alone** | **89** | | |
| R1 a lookup that does not cover the call | 18 | `RT12`'s `hidden(::Any)`, `RT12b`'s `g(::Any)` (T-202), gate n95's `width(::Any)` 4; Base's `_copyto_impl!` at `memoryref(::Union{MemoryRef{C}, Vector{C}}, ::Int64)` 12 (gate n74's ODE programs) | counted as left to dispatch by compiler §2.7's rule (rule 5: a match that does not cover the call), which the record and the bits follow; **the code compiles the cases and Julia's `MethodError` in the rest** where every match is a case (`debug/copyto.jl`; the review's E-603 for `RT12b`, at both policies), so nothing is dispatched there and the walk agreed with the code. The rule is wrong there: [open issue 294](../../../writeup/open-issues.md) |
| R2 the walk at its bound | 31 | the table, plot and report programs (gate n74), each walk stopped at 400 signatures | the record reads on (its query's bound is 400 records, not reached) |
| R3 the instances the code's edges name | 40 | the ODE programs: the front end's `_problem(::Any, …)`, `_core_function(::Any/::Compiled/::Dynamic, …)`, `_mass_matrix(::Callable{…})`, `_system(::All{…})`, `_is_identity(::AbstractMatrix)`, `_problem_of` | I4: the record follows the code's edges, into instances compiled at a `@nospecialize` signature or at a value known by its trait; the walk reads callees at the call's types, or stops at W4's call |
| **Root causes that differ** | **6** | | |
| C1 a joined variable's types in another order | 2 | `RT12`, gate n84's `digest` | §2.1: the same types, listed in the order the code assigns them |
| C2 a value from `iterate` | 3 | `RT12` 2, `digest` 1 | §2.1: followed to the container the loop iterates ("an element of `Vector{Any}`"); the walk: a field of the iteration's tuple |
| C3 a global | 1 | corpus row Z1's `undefined_z1(q)` | §2.1: the reaching definition is the global, not constant; the walk: "a value of type Any" |

- **No line in I1's direction for reader 12:** each of the walk's sites the record does not name is in code the session
  does not run (W1, W5), is no call there (W2, W3, W4), by the rule the code's bits follow.
- **The switch's condition (§9 of the design) holds:** no line in I1's direction but `ODECore`'s asserted result (accepted
  as not K1, open issue 287), and every other line of a class §2.1 to §2.3 names. TraitWorld `fta3b` is fast-forwarded to
  the switch (`fta3b-dev`, 386e514), gate n110's expected failure flipped (experiments 4a60f7af).
- `reader12class.py` puts a line it cannot place in "unclassified", but four classes are decided by the entry or the
  site's kind, not by the line's call (the review's F3): W1 (any walk-only line of the entries `CP_Prog1`, `CP_Prog2`,
  `CP_Prog4`, or a `setproperty!` in `refresh!`), W4 (any walk-only line of kind `callee`, or an `Expr`/`Num` call), R2
  (any record-only line of an entry whose walk reached 400 signatures), R3 (any record-only line of an entry with a
  walk-only `callee` line, or in a frame `ODECore._…`). So a new difference in those entries would be put in one of them,
  not in "unclassified". Their lines were checked by hand, here and by the review (every W4 line; W1's tally; samples of
  R2 and R3). Keyed on the line (the frame's instance and the call) before it serves another reader's switch.

## 10. E-601: the reports before and after the switch

`reports.jl`: ten programs' `fully_typed` and four `verify_main`s, on the base (julia `next` 61c6ba31b3, TraitWorld
a1892da; `logs/reports-before.log`) and on the switch (`logs/reports-B1.log`: 0b58fe1504 with 8708302; `logs/reports-B2.log`:
7a4553cdfb with 40fa3b7; `logs/reports-2.log`: the merge candidate). Against the base:

- **Root causes back** (B1 had lost them to the record's defects fixed in 33b6b999d7, 7a4553cdfb): `total`'s and `nested`'s
  sites and `getdata`'s result read "field `data` of `Holder` is declared AbstractVector", `viaglobal`'s "field `x` of
  `Base.RefValue{Any}` is declared Any", as on the base (B1: "a field of …, read by a name not known when compiled").
- **A fault at its own site:** the base joined the build's faults to the walk's sites by file and line, so two calls on one
  line were one: `nested`'s `+(::Any, ::Int64)` was "a call a build resolves" though the build refuses it; `RT12`'s
  refusals named `g(::Any)` where the build refused `+(::Any, ::Any)` at that line. On the switch each fault is at the
  session's site for its call: `nested` 2 refusals, `RT12` 6 refusals and its 2 session sites `g(::Any)`, `hidden(::Any)`.
- **T-202:** `RT12b`'s `g(::Any)` is reported as a session site (`isfullytyped(r; session = true)` false), by compiler
  §2.7's rule; the code compiles the two cases and `MethodError`, so nothing is dispatched there (E-603; open issue 294).
- **`verify_main(sloppy)`:** its holes are `Base.add_sum(::Any, ::Any)` at `reduce.jl` 261 to 443, where the base named
  `identity(::Any)` (one method that covers `Any`, resolved; the walk's line join).
- **One regression, fixed:** `verify_main(main1)` named TraitWorld's `implements(::Type{Callable{…}}, ::Type{Dynamic{Z}})`
  as a pirate: the check's edges include each folded membership answer's `Core.implements` method. A membership's method is
  no pirate's method a call selects (lowering §14, compiler §5.6; TraitWorld 386e514).
- `verify_main`'s targets and entry points: unchanged (the walk's, open issue 291).

## 11. The merge candidate (`final.sh 2`)

julia `fta3b` 85af4bf40d (its build of 02:57; the suites' header names the tree's head, 2f63aac852, committed after the
build and not built into it), TraitWorld `fta3b` 386e514, TraitDifferentialEquations 21797a5, experiments `main`
09cd3dca for the workspace's gates; compute nodes csp14c01, csp14c02, QoS standby; one run.

| What | Result | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103; the five expected failures X14, Y6, Z9, N13, N14 | `logs/check-c2.log` |
| the library's 26 files | 25; **`fullytyped.jl` fails** at "a recursion cycle through plain code" (§12) | the same |
| every gate | 142 of 144: the workspace's n108 (its C-188 expected failure, flipped by S4; the stage's n108 passes) and n75 (fails on the base, open issue 289) | the same |
| the 9 stage gates; the stage's n108, n109, n110 | all pass; **n110 passes on the switch** (T-202) | the same |
| the four trimmed builds (table, report, plot, ode) | 0 errors each; every binary's output equal to the session's, PNGs equal | `logs/m-builds-2.log` |
| E-601's reports | as `B2` (§10), the membership's method no longer named a pirate | `logs/reports-2.log` |
| the ODE port's suite, the forks' session check, NetworkDynamics' subset | the port's suite passes; the forks' check passes (digests equal, 26 steps; the REPL's marks 20 of 20); NetworkDynamics' subset as on step (a), its two known failures (`diffusion_test.jl:111`, and the mass matrix `ArgumentError` of `diffusion_test.jl` and `inhomogeneous_test.jl`) | `logs/suites-2.log`, `logs/tde-2.log`, `logs/forks-2.log`, `logs/nd-2.log` |

## 12. After the merge candidate: the library's cycle test

- **The case:** TraitWorld's test "a recursion cycle through plain code" (`test/fullytyped.jl`) asserted the walk's
  session site, `hh(::Any)` in the plain `g`. The record names `f`'s call of `CyclePlain71.g` (a call of an unknown
  function value), with the cause "field `g` of a value of type Module".
- **The session's code** (`debug/cycle71.jl`, `cycle71b.jl`, `cycle71c.jl`; `logs/debug-cycle71*`): `f`'s code by facts,
  inferred in the cycle at its first call, types `CyclePlain71.g` `Any` and leaves the call to run time (`nortsite`,
  `nodyncall` cleared); a fresh inference by facts at the same signature, before or after the call, types it
  `Const(g)`; a record made on demand has the same result and effects. The same on `next` (`logs/debug-cycle71c-next.log`):
  the walk inferred `f` afresh and hid it. `g`'s plain code invokes `hh(::Any)` (the record of that code: a fact), so the
  walk's site was no call left to dispatch. The record reads the session's code: its site is the code's. Open issue 293.
- **Two changes:** the record's origin names no field at a module's property (a module's binding read by `getproperty`
  is the call's result; julia 2f63aac852); the test asserts that the session's sites are in the cycle's code and that no
  cause names a module's binding a field (TraitWorld 59fb616, mine). After the review (its S3) the test pins the one site,
  `f`'s call of `CyclePlain71.g` (kind `callee`, in `f`'s code), and names open issue 293, so that its fix flips it
  (TraitWorld 929d206; `fullytyped.jl` alone, julia 2f63aac852: passes, its cycle set 4 of 4, `logs/fullytyped-t1.log`,
  whose header reads `59fb616+dirty`: the tree as committed in 929d206 a minute later).
- **Rechecked** on julia 2f63aac852 and TraitWorld 59fb616 (`c3`, `b4`, `reports-3`), the parts the two changes touch: the
  corpus 98 of 103 (the five expected); **the library's 26 files pass**; gates n9, n74, n83 to n85, n95, n101 and the
  stage's n108, n109, n110 pass; E-599 as before (0 answers that depend on the order); the probe of `verify_main` as
  `b3`; E-601's reports equal to the merge candidate's. The trimmed builds and the suites read no root cause and were
  not run again.
