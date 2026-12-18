# FT-A3: the record of each inferred call (E-596, E-597)

The probe of [move 3's design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) (W-192 FT-A3; the registry's
E-596). Its question: does a record of the design's schema, written by inference, answer what the present readers
answer? Counts, no timings.

## What it is

- **The record** (julia branch `fta3`, `Compiler/src/callrecord.jl`): while `Compiler.CALL_RECORD[]` holds a table,
  inference keeps, per frame, each call a statement makes as the hooks meet it (`abstract_call_known`: the callee and the
  argument types, flow-sensitive, nested calls included; `abstract_call_gf_by_type`: whether the matches cover the call),
  the statement's result, effects and `CallInfo` (where `stmt_info` is set), the frame's typed code as written
  (`finishinfer!`), and per closed check its run (owner, entries, code instances, the verifier's errors). Off, it costs one
  global read per call and per frame. A probe's form: one global table, not the design's `analysis_results`.
- **The design's columns** (`probe.jl`): what settled each call (`stmt_kind`: a fact, a split, an operation, a declared
  function, a `Callable`, a builtin; or a run-time site, left to dispatch, no method, a covering match the build cannot
  invoke), the returning paths of the code as written, the line, the callee's code by the code as written (the instance a
  call invokes, never a constant's frame), the origin of an argument.
- **The comparisons**, per reader of [the review's §2.1](../../../writeup/reviews/2026-12-13-architecture-fable.md):
  - reader 4 (the verifier in a check, programs' and packages'): the verifier's errors by line and class (unresolved, only
    raises, no method) against the record's calls not settled in the frames reached from the entries;
  - reader 5 (the boundary pass): the uses the hook recorded during the check against the same pass replayed from the
    record's calls (TraitWorld branch `fta3`: `_boundary_at!`, `_boundary_abstract_at!`, the tap `_BOUNDARY_TAP`);
  - reader 12 (the session walk): its sites by line and kind, and its first root cause's class, against the record's of
    the frames it inferred;
  - reader 1 (the facts inference): each session code instance's `nortsite` and `nodyncall` against the rows that explain
    them;
  - reader 10 (the box check): open issue 251's sixteen methods in ten cases (`../w158/g-probes/artifacts.jl`), faults by kind and line;
  - the size: the compact record (12 bytes a call, types only where a query names them) against the compressed typed code
    as written; the edges a verdict would carry; the calls whose result rests on a declaration or on a callee's code.
- **The cases:** `rows`: A1, E, X6, Y4, Z3, Z5, N9, N12, P1 of the must-refuse corpus (`../must-refuse/rows/`), the
  registered ones, and N2, X4, Z2 (added after the first run, whose rows met the boundary pass once), each package checked
  in `@warn_not_fully_typed` (the same check; the package defines, so its program is checked too); `box`: open issue 251's
  cases; `tablecore`: `TableCore`'s package check; `session` and `session2`: two programs with calls a session leaves to
  run time (the registered rows' programs have none), for readers 12, 1 and 4 (added after the first run).
- **A variant** (`FTA3_CONSTFRAME=1`): a call of a function that forces constant propagation (`getproperty`,
  `setproperty!`) read at its constant's frame, as the design's §2.1 proposes.

## How to run

On a compute node, from the workspace root:

```
tools-local/onnode.sh -c 4 -t 0:45:00 -- bash <experiments tree>/implementation/fta3/run.sh <tag> [rows|box|tablecore|session|session2 …]
FTA3_CONSTFRAME=1 tools-local/onnode.sh … run.sh <tag> rows tablecore     # the variant
```

`env/` names TraitWorld `wt/fta3-tw` and TraitTables; the depot `wt/fta3-depot` comes first, the workspace's after it (the
library is compiled there once). Each case writes `logs/probe-<case>-<tag>.log`: per row and reader the counts and every
disagreement, then the totals. Each case starts afresh: a preempted job is run again with the same tag.

## Results

### 2026-12-18

julia `fta3` c110601b7d (off `next` fbf12a7546), TraitWorld `fta3` 458a20f (off `unified` 05cd994), TraitTables
e1ec1f4; one thread; nodes csp14c01, csp14c02 (QoS standby, 4 cores, loads 9 to 25 of 128); one run each (counts).
Logs: `logs/probe-<case>-t10.log` (the final rules), `logs/probe-<case>-t9cf.log` (the variant),
`logs/probe-rows-t3.log` (the first run, before the record stated the optimizer's rules on a call as written).

| Reader | Cases | Count | Disagreements |
|---|---|---|---|
| 4, the verifier in a package's check | 12 rows (21 checks); `TableCore` (7 checks) | rows: verifier 8, record 9, both 8; `TableCore`: verifier 3, record 10, both 3 | none where the record settles a call the verifier refuses; 8 the other way, all `setproperty!`/`setindex!` instances at a field name that is no constant. **Variant: rows 8 of 8, `TableCore` 3 of 3** |
| 4, the verifier in a program's check | 9 rows' programs; `RT12`; `RT12b` | 10 of 10; 4 of 4; verifier 0, record 1 | `RT12b`: a set by use (the build branches over the types counted at a `Vector{Any}`'s elements) |
| 5, the boundary pass | Y4, N2, X4, Z2; `TableCore` | 29 uses; replayed from the record 29; both 29 | none |
| 12, the session walk | `RT12` (48 signatures read); `RT12b` | sites 4 of 4; the first root cause's class 4 of 4 | `RT12b`: the record names a call the walk misses (a match that does not cover the call; the code's `nodyncall` is cleared): traits T-202 |
| 1, the facts inference's bits | the programs' session code | 47 code instances; `nortsite` and `nodyncall` explained by a row in 47 and 47 | none |
| 10, the box check | 251's 16 cases | 14 of 16 | `p3_inlined`, `p4_inlined`: the optimized reading's fault is in the inlined callee; 251's reading (b) on the record: 6 of 16 with a fault, each inlined and not-inlined twin alike |
| 6, the walk's inputs | rows; `TableCore` | branches in the module's frames at a stand-in 7 and 42, each with a recorded call as its condition; type tests as builtin rows 7 and 29 | not compared |

- **Size:** `TableCore`'s check, 2,326 frames, 9,666 calls, 1,145 with types; the compact record 142,628 bytes against
  503,658 bytes of compressed typed code (28 %); the rows 4,272 against 16,470 (26 %).
- **A verdict's edges** (`TableCore`'s first check, 21 entries): 289 instances, 6 method-table signatures, 61 holding a
  stand-in.
- **Calls resting on a declaration, or on a callee's code:** `TableCore`'s check 105 and 5,136; the rows' checks 3 and 68;
  the session code 0 and 66.
- **The first run** (`t3`): one call the record settled and the verifier refused, row Y4's program (`["a", args...]`, a
  splat of a `Vector{String}`), before the record stated a splat's rule; and a probe bug (no targets through a union split
  of a splat).

## E-597: the record's rules after the review of the design

[The Opus review](../../../writeup/reviews/2026-12-18-fta3-design.md) (its probes: `../fta3-review/`) asked for rules the
design lacked. `probe2.jl` is the review's probe (`../fta3-review/probe.jl`) with the revision's rules, each marked
`(revision)` and on by default (`FTA3_REV=0` turns them off):
- **B2,** a call read at its constant's frame where that frame is settled below and the instance is not, and the callee
  can be inlined (a `ConstPropResult` or a `VolatileInferenceResult`); a callee without a record is judged by its code's
  bits;
- **rule 3,** a call inference evaluated to a constant the optimizer puts in its place reaches nothing;
- **rule 6 (B5),** a lookup flagged ambiguous is left to dispatch (`FTA3_AMBTARGETS=1` keeps its targets);
- **rule 8 (B3),** a call left to dispatch reaches only the cases the inliner emits (`FTA3_RULE8=1`, the default;
  `=2` without the cut at unknown static parameters; `=0` off); the first reading of B3 (`FTA3_B3=1`: a lookup with two
  matches at signatures that are no dispatch tuple left to dispatch) is refuted (run q2);
- **B4,** julia `fta3` 15e592fb49: the writer records a call of a callee that is no constant;
- keys by callee as well as file, line and class; `FTA3_FRONTIER=1`: the frontier between the record's reach and the
  build's code, and each fault the record names alone attributed to the first row past it; each fault the verifier names
  alone with its inlining stack.

    tools-local/onnode.sh -c 4 -m 48G -t 0:59:00 -- bash <this>/run2.sh <tag> [cprows allrows tablecore odecore session session2 …]

### 2026-12-18

julia `fta3` 15e592fb49, TraitWorld `fta3` 458a20f, TraitTables e1ec1f4, TraitDifferentialEquations 21797a5; one
thread; nodes csp14c01, csp14c02 (loads 7 to 45 of 128); one run each. Logs `logs/probe2-<case>-<tag>.log`.

| Run | Rules | Case | Result |
|---|---|---|---|
| q6 | the design's (B2, rules 3 and 6, B4; no rule 8) | CP1 to CP4 | reader 4: package 1 of 1 (by callee 2 of 2), programs 0 of 0; 10 calls read at their constant's frame |
| q6 | the same | every corpus row (103) | reader 4: package 37 of 37, programs 39 of 39 (by callee 39 of 39, 40 of 40), none either way; reader 5: 49 of 49; reader 12: the walk 9 sites, the record 12, both 9 (the root cause's class 7 of 9); row Z1 passes; reader 1, the design's `below`: 255 of 6,417 instances differ (234 Base `isequal`/`==` at `WeakRef`, 12 `hash`, 6 rows U1 and U9, 3 Base printing) |
| q6 | the same | `TableCore` | reader 4: 3 of 3 (by callee 3 of 3); reader 5: 25 of 25; 148 calls read at their constant's frame; size 98,816 against 373,502 bytes (26 %) |
| q6 | the same | `RT12`; `RT12b` | 4 of 4; verifier 0, record 1 (a set by use) |
| q6 | the same | `ODECore` (43 checks) | reader 4: verifier 541, record 1,871, both 539, **verifier only 2**, record only 1,332; by callee 748, 2,852, 730, 18, 2,122; 593 calls read at their constant's frame; size 3,557,144 against 10,616,395 (34 %); the first check's frontier: the build has 1,465 instances, the record reaches 4,005; of the 655 faults it names alone, 634 lie in frames the build has not, past rows the record classes as not settled (a splat of unknown length 374, a lookup with unknown static parameters 211, another lookup left to dispatch 49) |
| q7 | q6 with rule 8 | `ODECore` | reader 4: verifier 541, record 779, both 407, **verifier only 134**, record only 372 (the closed build compiles through calls Julia's inliner leaves) |
| q7 | q6 with rule 8 | corpus, `TableCore`, CP rows, sessions | as q6 |
| q8 | rule 8 without the cut at unknown static parameters | `ODECore` | as q7 |
| q9 | q6 keeping an ambiguous lookup's targets | `ODECore` | as q6: the 2 faults the verifier names alone stay |
| q10 | q6, with the build's callers of each fault the verifier names alone | `ODECore` | `some.jl:35` is in `convert(::Type{Union{Nothing, Dynamic{…}}}, ::Any)`, which the build reaches from `setproperty!` at a constant name inlined into `_sync_in!` and `attach!`; the record read `setproperty!`'s instance (whose `convert` at the union of the field types is left to dispatch and has no target), the build its constant's frame: neither is settled |
| **q11** | **q6 with B2's completion: both frames read where neither is settled (the design's final rules)** | `ODECore` | reader 4: verifier 541, record 1,873, both 541, **none the verifier names alone**, 1,332 the record alone; by callee 748, 2,854, 732, 16 (two lines where both name a fault, the callee named apart), 2,122; 593 calls read at their constant's frame; size 3,614,184 against 10,740,743 (34 %); reader 5 2,131 of 2,131 without module prefixes |
| **q11** | the same | corpus; `TableCore`; CP rows; `RT12`; `RT12b` | reader 4: 37 of 37 and 39 of 39 (by callee 39 of 39, 40 of 40); 3 of 3; CP 1 of 1 and 0 of 0; 4 of 4; 0 against 1; reader 5 49 of 49 and 25 of 25; sizes 30 % and 26 % |
| q2 | the first reading of B3 | `ODECore` | verifier only 402: refuted |
