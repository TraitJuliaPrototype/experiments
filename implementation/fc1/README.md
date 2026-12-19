# Step (c)'s preconditions: recursion cycles, ambiguous lookups, asserted results (W-192, FT-A3, stage fc1)

A stage before move 3's step (c) ([the design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) §4). By one
Opus agent, no further agent. The registry's E-608 to E-612. It builds the record's rules for a recursion cycle (rule 11,
open issue 296, the review of FT-A3's design B6), checks the rule for an ambiguous lookup (rule 6, B5), names asserted and
disjoint results in the record (open issue 287), wires the mode's `members_final` and `declarations` (the review of (a),
S2) and tests the marking under two orders of a check's entries (the review of (b), F4). Step (c) itself (readers 1 and 4
on the record) is not in this stage.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `fc1` | `next` 69996fbfb2 | `wt/fc1-julia` (seeded from `julia-next` by `wt/fc1-seed.sh`; `seedcheck.sh --fix`: 17 manifests fixed; `julia-next` 0 findings after) |
| TraitWorld | — (no change) | `unified` 929d206 (the gates, the checks); 96a41bb (the shadow, as E-604 ran it) | the workspace's `TraitWorld`; `wt/fc1-tw96` (detached at 96a41bb) |
| experiments | `fc1` | `main` fe911afe | `wt/fc1-exp` (this directory; gates n113 to n116) |
| writeup | `fc1-writeup` | `main` dfef74f | `wt/fc1-writeup` |

## How to run

On compute nodes (`tools-local/onnode.sh`, QoS standby), from the workspace root. `JT` names the julia tree (default
`wt/fc1-julia`; the base `JT=julia-next`), `DEPOT` a depot of its own per tree and library (`wt/fc1-depot`,
`wt/fc1-depot-sh`, `wt/fc1-depot-next`).

```
tools-local/onnode.sh -c 8 -t 3:00:00 -- bash <this>/check.sh <label> corpus lib all 'wt:n10[89]_*' 'wt:n11[0-6]_*'
tools-local/onnode.sh -c 4 -m 48G -t 1:30:00 -- bash <this>/shadow.sh <label> cprows session rows tablecore odecore
SHADOW=1 LIB=wt/fc1-tw96 DEPOT=wt/fc1-depot-sh tools-local/onnode.sh -c 8 -t 1:30:00 -- bash <this>/check.sh g<label> 'n9_*' 'n74_*' 'n8[3459]_*' 'n95_*' 'n99_*' 'n101_*'
SESSION_ALL=1 tools-local/onnode.sh -c 4 -m 48G -t 1:30:00 -- bash <this>/shadow.sh s<label> rows   # reader 1 on every session frame
tools-local/onnode.sh -c 4 -m 32G -t 1:00:00 -- bash <this>/probes.sh <label> faults      # the cost (E-608)
python3 <this>/compare.py ../f294/logs/faults-f2.tsv.gz logs/faults-<label>.tsv
JULIA_RECORD_SESSION=1 tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this>/run.sh <label> wt/fc1-julia <this>/debug/weakref.jl   # B6
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this>/run.sh <label> wt/fc1-julia <this>/debug/u19.jl          # B5
python3 <this>/reader1class.py logs/shadow-*-<label>.log logs/shadow-g<label>.log; bash ../fta3b/summarize.sh <the same logs>
tools-local/onnode.sh -c 8 -m 48G -t 2:00:00 -- bash <this>/mbuilds.sh <label>
tools-local/onnode.sh -c 8 -m 48G -t 2:00:00 -- bash <this>/suites.sh <label>
```

Each writes `logs/<what>-<label>.log`; a preempted job is run again with the same label.

## 1. What was built (julia `fc1`: 9e708087a6, d4c1f34eef, 5d338898eb, 3e65f9e96e)

- **Rule 11, recursion cycles (open issue 296, B6).**
  - `finish_cycle`: a plain cycle joins its members' `nodyncall` after its passes, as a cycle with a method in fully typed
    mode does (296's proposal (a)). Nothing reads the bit between a plain cycle's passes and its code's end.
  - The record (`callrecord.jl`): a call into a member of its frame's own cycle (`record_cycle_members`: the frames from
    the cycle's top to the end of the call stack) is flagged `CRF_CYCLE`, takes no bits from code not finished, and is
    read at its instance, never at a constant's frame (compiler §2.3's "a member of a recursion cycle"). Where the cycle
    is finished, `record_share_cycle!` joins every member's answer (`record_answer`: its rows, below its settled calls;
    for a member without a record, its code's bits after the passes) and writes it to each member's record
    (`CallRecord.cycle`) and below each `CRF_CYCLE` row. A frame that calls itself is a cycle of one.
  - The shadow's reader 1 reads `record_answer`, the cycle's share included.
- **Rule 6 (B5):** unchanged; checked (gate n115, §4).
- **Asserted and disjoint results (open issue 287):** `split_result_flags` flags a row of an operation's split in a
  closed build `CRF_ASSERTED` where a branch's result is wider than the declared result and `CRF_DISJOINT` where it is
  disjoint, as `ir_inline_unionsplit!` decides each case: the constant the inliner puts in place (a concrete result),
  else both the instance's result (`Any` where it has no code) and the constant frame's; not at a `Callable`'s split. The
  row keeps its callee. The shadow's reader 4 keys each flagged row as the verifier keys `Core._declared_wider` (class
  asserted) and `Core._declared_disjoint` (class disjoint, whatever the program asks).
- **S2:** `closed_program(::NativeInterpreter)` reads `mode.members_final`; `reads_declarations(::NativeInterpreter, sv)`
  reads `mode.declarations` (`:every`; `:fully_typed` with the frame's method in the mode; `:none`). The values are those
  the predicates computed: no verdict changes (the corpus and every gate, §8).
- **F4, a check's rows decided again (`record_decide_check!`):** a row written while a target had no code is flagged
  `CRF_UNDECIDED`; where the check's last round is finished (before the verifier), every such row of every record of the
  check (`ClosedCheck.codes`, inlined code among it, and the constant frames their rows hold) is decided again over the
  finished records: its reading at a constant's frame, at both or at its instance, and its `below`. A constant's frame's
  record keeps its finished code's bits (`CallRecord.bits`, written in `finish!`), which the decision reads for a frame
  target. A `CRF_CYCLE` row keeps its reading.
- **Measurement only:** `JULIA_RECORD_SESSION` makes a session record every frame, so reader 1 compares plain session
  code too (the design's "a sample of session code compiled by facts that includes the optimizer half"); reader 1's line
  names the call the optimized code keeps (`the code's call:`), `-` where inference's half cleared the bit.

## 2. The runs

| Run | Build | What | Log |
|---|---|---|---|
| `q1` to `q6` | 9e708087a6 to 3e65f9e96e | the stage's gates as they were built | `logs/check-q*.log` |
| `d1` to `d4` | d4c1f34eef, 5d338898eb | the marking's order (F4): Dict's check, the end-of-check pass, the constant frames | `logs/order*-d*.log` |
| `a` | 9e708087a6, 5d338898eb, 3e65f9e96e | B5's rows U1, U9 (`debug/u19.jl`); an ambiguous lookup at a set (`debug/ambig.jl`); reader 1's unnamed lines (`debug/other.jl`, `debug/other2.jl` inside TableCore's package check) | `logs/u19-a.log`, `logs/ambig-a.log`, `logs/other*-a.log` |
| `w2` | 5d338898eb, `JULIA_RECORD_SESSION=1` | B6: Base's `WeakRef` instances after the corpus' session programs (`debug/weakref.jl`) | `logs/weakref-w2.log` |
| `c1` (faults), verify `c1` | 5d338898eb | the cost: every session code instance's bits and checks (`faults.jl`, E-605's), against `../f294/logs/faults-f2.tsv.gz` (`next` 69996fbfb2); the 89 that lose the bit re-derived | `logs/faults-c1.tsv`, `logs/lost-c1.tsv`, `logs/verify-c1.txt` |
| `fc1-julia`, `julia-next` | 3e65f9e96e, `next` | one cycle's members, `isequal(::K, ::Any)` and `==(::K, ::WeakRef)` (`debug/cycle89.jl`) | `logs/cycle89-*.log` |
| `next` | `next` 69996fbfb2 | gates n113 to n115 on the base | `logs/n11*-next.log` |
| `f1`, `gf1` | 5d338898eb | the shadow over the comparison set and the gates (reader 1's lines lost: `*` not imported in the verifier's module, fixed in 3e65f9e96e) | `logs/shadow-*-f1.log`, `logs/shadow-gf1.log` |
| **`f2`, `gf2`** | **3e65f9e96e**, TraitWorld 96a41bb | the shadow over the comparison set (the corpus' rows and programs, CP rows, two session programs, `TableCore`, `ODECore`) and gates n9, n74, n83 to n85, n89, n95, n99, n101 | `logs/shadow-*-f2.log`, `logs/shadow-gf2.log`, `logs/run-*-f2.log` |
| `s2` | 3e65f9e96e, `SESSION_ALL=1` | reader 1 over every session frame of the corpus' rows, the CP rows, the session programs | `logs/shadow-*-s2.log` |
| `c1`, `c2` | 5d338898eb, 3e65f9e96e | the corpus, the library's files, every gate, the stage's gates | `logs/check-c1.log`, `logs/check-c2.log` |
| `m1` | 3e65f9e96e | the four trimmed builds | `logs/m-builds-m1.log` |
| `s1` | 3e65f9e96e | the ODE port's suite, the forks' session check, NetworkDynamics' subset | `logs/suites-s1.log` |

All one thread (but the suites), one run each, on compute node csp14c01 (QoS standby). The base's logs are E-604's
(`../f294/logs/*-f2.log`, `shadow-gf2.log`: julia `next` 69996fbfb2, TraitWorld 96a41bb), whose gates' set lacks n89 and
n99.

## 3. Open issue 296 and B6: every cycle shares (E-608)

- **Gate n114** (`../gates/n114_cycle_shares.jl`, p6b's and p7's shapes): passes; on `next` it fails at (1), `ca`'s bit
  (`logs/n114_cycle_shares-next.log`).
  - (1) the plain cycle `ca` ↔ `cb`, `cb` keeping `leaf(%17)`: both bits cleared;
  - (2) `ftc`, fully typed, calling `ca`: its bit cleared, its code starts with the check;
  - (3) a trait module's `main` calling the cycle: not fully typed in a session, a session site names `leaf`;
  - (4) a fully typed cycle `fa` ↔ `fb`: each record keeps the cycle's answer, its call into the cycle flagged, the shared
    answer below it, read at its instance.
- **The cost** (`faults.jl` after the corpus' session programs, against E-605's run of `next`):

  | | `next` (E-605) | `fc1` |
  |---|---|---|
  | code instances | 90,460 | 90,593 |
  | `nodyncall` cleared | 16,476 | 16,606 |
  | the same instance, bit cleared by `fc1` only | — | **89** |
  | the same instance, bit set by `fc1` only | — | 0 |
  | **fully typed mode's checks** | **11** | **11** |

  Each of the 89, re-derived alone at its policy, keeps no call on a path that returns (`logs/verify-c1.txt`): each is a
  member of a cycle whose other member's code dispatches, or a caller of one (at least 11 callers: `haskey`, `in`,
  `Base.ht_keyindex`, `Base._isequal` reaching `isequal(::T, ::Any)`; the review, F2). `debug/cycle89.jl` shows one: `isequal(::K, ::Any)` and `==(::K, ::WeakRef)` (Base:
  `==(w, v::WeakRef) = isequal(w, v.value)`) are inferred together; `==(::K, ::WeakRef)`'s bit is cleared on both builds
  (in the cycle its code keeps `isequal` at `(K, Any)` as a call: the callee had no code to inline or invoke yet), and
  `isequal(::K, ::Any)`'s bit is set on `next` and cleared on `fc1`, though its code branches into `==(::K, ::WeakRef)`.
  So the 89 are this issue's hole in Base's own code. **Not large: no stop.**
- **B6** (`logs/weakref-w2.log`, a session that records every frame): of the 106 session instances of `==(::T, ::WeakRef)`
  and `hash` at a `WeakRef`, 85 have the bit cleared:
  - 73 with a record: each record names the call, its own row `isequal(_, w.value)` at `(T, Any)` left to dispatch
    (rule 4: a covering match at an abstract signature, which the session inlines outside a cycle: the cost the rule
    states), flagged a call into its own cycle, the cycle's answer 2 (a call left to dispatch);
  - 12 of the system image, without a record: their code keeps `isequal(%1, %2)` or `hash(%1, _3)` at `Any` (more methods
    than inference splits).
  - None unexplained.
- **Reader 1** (§7): frames finished in a recursion cycle whose bit is cleared while the record names no call, 44 to 0 on
  the comparison set; on the gates 8 to 2, both named by a row left to the program's members.

## 4. B5: an ambiguous lookup (E-609)

- **Gate n115** (`../gates/n115_ambiguous_lookup.jl`): owner-only `g115(x::Sh115, y::Int)` and `g115(x::A115, y)` of a
  module that declares facts, called in a fully typed method at an element of a `Vector{Sh115}`: Julia's lookup returns
  the covering method with `ambig = true` (`logs/ambig-a.log`: one match, flagged); the record's row is left to dispatch,
  `CRF_AMBIGUOUS`; `nodyncall` cleared; the code keeps the call; at a `B115` it returns 1 (the member's own method). At
  `Vector{A115}` (concrete), "no method" in the record and `MethodError` in Julia. Passes on `fc1` and on `next` but for
  the last assertion (`record_answer`, which `next` lacks): rule 6 was built before this stage.
- **Rows U1 and U9** (`logs/u19-a.log`): their five fully typed session instances with the bit cleared and no row naming a
  call are no ambiguous lookup on a build with open issue 294's rule:
  - `arU1(::Dynamic{All{ConvertsTo{Float64}, ShpU1}})`: an operation's call (kind 3) whose code keeps the dynamic call
    past its cases (`arU1(%1)`);
  - `samekey(::ShpU9, ::ShpU9)`: declared calls of `isequal` and `hash` (kind 4), the code's dynamic calls and
    `Core._declared_result` checks;
  - `scaledU1` at the box, at the intersection, at `SqU1`: faults reached only on paths that raise (the method raises at
    `convert`, which has no method at the box: the row's U1 refusal).
  - The first two the bit counts and compiler §2.7 and traits §14 do not (an operation's or declared function's call is
    no fault); the bit is left so (§9, mine): the check it places asks the build's check, which refuses a member's fault
    behind such a call. Open issue 288's classes.

## 5. Open issue 287: asserted and disjoint results (E-610)

- **Gate n116** (`../gates/n116_declared_results_named.jl`, n89's shapes): `OddIO`'s `write` disjoint, `Wide`'s wider,
  every result the build's check names at a flagged row (frame, statement); none named or flagged for Base's streams.
- **Reader 4, the comparison set:** the verifier 1,096, the record 5,488, both 1,096, **none the verifier alone** (the
  base: 1,096, 5,483, 1,095, one, `ODECore`'s `getproperty(::Dynamic{ODEProblemTrait{…}}, ::Symbol)` at `dynamic.jl:45`,
  asserted). The record alone 4,392 (the base 4,388): 4,374 past a row it leaves to dispatch (open issue 286), 18 in
  frames the build has, of which two new are asserted flags where the build inlined a branch within the declaration
  (`parameters_at(::ODESolution, ::Float64)`, `parameter_values(::ODESolution)`: the safe direction the rule states).
  Programs 46 of 46.
- **The gates** (with n89 and n99): package 17 of 17, programs 9 of 9, none the verifier alone; n89's and n99's asserted
  and disjoint results named. The record alone 2 and 16 (the base, without n89 and n99, 2 and 8).

## 6. S2 and F4

- **S2:** wired (§1). The corpus, every gate and the trimmed builds as before (§8).
- **F4, gate n113** (`../gates/n113_marking_order.jl`): `Dict`'s check with its target that has no code alone
  (`print(::IOContext{IOBuffer}, ::Int64)`) as an entry before and after `dict`; `dict` alone twice; a recursion cycle
  `c1` ↔ `c2` with constants, its members as entries in either order; an entry outside the cycle calling a member with
  constants. Each record present in both checks compared by frame and statement: the marking and `record_answer`.
  - **Before the end-of-check decision** (d4c1f34eef, `logs/order3-d3.log`; the queue infers the last entry first): with
    `dict` inferred first, `_checkaxs`'s call of `string(…)` is read at both (43 rows read at both, 12 undecided); with
    `print` first, at its instance (32). The marking depended on the order.
  - **After** (5d338898eb, 3e65f9e96e): passes. What differs is inference's own: whether it made a constant's frame for a
    call (`Dict` 31 records, the cycle 2, the outer entry 3: `outer`'s call of `c1` has a frame where `outer` is inferred
    first and none where `c1`'s code exists already, `logs/order4-d4.log`). The gate allows exactly a statement with a
    constant's frame in one order only; [open issue 297](../../../writeup/open-issues.md#5-implementation-and-measurements).
    After the review (F7) the gate allows only a statement with constant frames in one order and none in the other, at an
    equal answer of the record.

## 7. The shadow log by reader and class (E-612)

`reader1class.py` (classes in its header), `../fta3b/summarize.sh`. Reader 1's lines in I1's direction: the code clears
`nodyncall`, the record names no call left to dispatch.

| Reader 1, in I1's direction | comparison set, `next` | comparison set, `fc1` | gates, `next` | gates, `fc1` |
|---|---|---|---|---|
| a call left to the program's members (a package's check; a splat's nested call among them) | 1,143 | 1,143 | 133 | 133 |
| a fault reached only on a path that raises | 441 | 441 | 17 | 17 |
| a call at an open value in a package's check | 101 | 71 | 5 | 5 |
| a call evaluated to a constant (rule 3): inference merges its callee's bits | — | 35 | — | 6 |
| a target with no code; a target whose code the check keeps none of | 14 | 8 | 6 | — |
| an operation's, declared or `Callable`'s call past its cases (a session) | 2 | 2 | 7 | 7 |
| an operation's call in a check's round before its set's members are known | — | — | 63 | 48 |
| a splat's call its nested row settles (a `Callable`'s call) | — | — | 12 | 12 |
| other (unnamed) | 43 | **0** | 6 | **0** |
| total | 1,744 | 1,700 | 249 | 228 |
| of which frames finished in a recursion cycle (the compiler's class) | **44** | **0** | **8** | **2** |

- Both columns are read by the same classifier. The base's logs (E-604's) have no "the code's call" and no
  `CRF_UNDECIDED`, so the constant and undecided classes cannot be named there: its "other" holds them and the 44 lines
  of frames finished in a cycle that no row explains. On `fc1` the gates' two frames finished in a cycle are the box's
  forwarders of a test trait (`put16!` at `Dynamic` and `Compiled`), each named by its row left to the program's
  members.
- The other way (the record names a call left to dispatch, the bit is set): comparison set 139 to 141 (a recursion cycle
  2 to 4), gates 56 and 56.
- **Reader 1 over every session frame** (`s2`, `JULIA_RECORD_SESSION`): 20,148 session frames, 19,815 alike. In I1's
  direction: a fault reached only on a path that raises 13, a constant (rule 3) 3, an operation's or declared call 2,
  unnamed 2 (TraitWorld's `isfullytyped(::MethodCheck)`, twice: both bits cleared by inference's half, every row settled
  with nothing below; the candidate, an edge with no code read at the session's code of another policy, F6's class, is
  not checked); the package checks the rows run, 54 and 1 of the classes above. `nortsite`: 98 frames with a run-time site
  in the code's bit the record does not name, each below a row left to dispatch (inference merges the matches' bits; the
  record reads below a settled row only): such a frame is a fault by its call left to dispatch either way.
- **Reader 4:** §5.
- Every class left is open issue 288's (the bit's merge of every call's effects against the record's rules by path; a
  call the design takes as resolved or no fault, which the check's or the session's code leaves to dispatch), open issue
  286's (past a row the record leaves to dispatch), or open issue 297's; none is a call the code dispatches on a path
  that returns that the record calls settled and the design does not.

## 8. The checks

| Check | Result | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103; the expected X14, Y6, Z9, N13, N14 | `logs/check-c1.log`, `logs/check-c2.log` |
| the library's 26 files | 26 of 26 | the same |
| every gate (the workspace's `run_all.sh`) | 147 of 148: `n75_load_compiles` (open issue 289, as on the base) | the same |
| the 9 stage gates; n108 to n116 (this branch's) | pass | the same |
| the four trimmed builds (the demo environment: TraitWorld 929d206, TDE 21797a5, TraitMakie 1888698, TraitTables e1ec1f4) | 0 errors each; every output equal to the session's, PNGs equal; table 4,877,832, report 7,502,552, plot 7,115,128, ode 6,784,808 bytes (against the base, f294's `m2` on 69996fbfb2: +856, −384, +2,224, −1,440; the size changes are not explained, the review's candidate `closed_nospecializeinfer_call`, which reads `nodyncall`) | `logs/m-builds-m1.log` |
| the ODE port's suite | passes (64 s) | `logs/suites-s1.log`, `logs/tde-s1.log` |
| the forks' session check | pass | `logs/forks-s1.log` |
| NetworkDynamics' subset | the two known failures (`diffusion_test.jl`, `inhomogeneous_test.jl`: an algorithm without mass matrices at a DAE) | `logs/nd-s1.log` |

## 9. Choices (mine)

- **Every cycle shares, in the bits and the record** (296's proposal (a), the main session's): the plain cycle's join after
  its passes; the record's share written where the cycle is finished, in each member's record and below each call into
  the cycle; a call into one's own cycle read at its instance.
- **A member without a record joins the cycle's answer by its code's bits** after the passes (a session's plain member of
  a cycle with a fully typed one), as §2.3 reads a callee compiled without a record.
- **A check decides again only the rows written while a target had no code**, over every code the check made; the
  session's rows stay as written (a session has no end; its code is its history's).
- **An asserted or disjoint flag reads both the instance's and the constant frame's result** where the inliner may run
  either (the safe direction: a flag the build's code may not need); a concrete result's constant exactly.
- **The bit's count of an operation's or a declared call's dynamic call past its cases is not changed** (B5, §4): the
  check it places asks the build's check; its reading is open issue 288's at step (c).
- **S2 wired, not removed**; `return_type`'s answers keep reading declarations in fully typed frames (the design's table
  corrected to the code).
- **Gate n113 allows inference's own order dependence** (a constant's frame made in one order only) and fails on any
  other difference; the cause is open issue 297.
- **`JULIA_RECORD_SESSION`,** a measurement switch read where it is asked, for reader 1 over plain session code.

## 10. What did not hold

- The review's premise for B5: rows U1 and U9's bits are no ambiguous lookup on this build (§4).
- F4's expectation that the marking is the same whatever the order: it was not (§6), and with the fix inference's own
  constant propagation still is not (open issue 297).
- Reader 1's lines do not fall to F5, F6 and open issue 286 alone: they fall to open issue 288's classes, each named
  (§7), but two lines of the session-wide sample.

## 11. After the Opus review ([the review](../../../writeup/reviews/2026-12-19-fc1.md), merge after changes; its probes `../fc1-review/`, E-613)

| Finding | What was done | Where |
|---|---|---|
| F1 | the trimmed builds compared with the base, f294's `m2` on 69996fbfb2 (§8): +856, −384, +2,224, −1,440 bytes on 3e65f9e96e; not explained (candidate: `closed_nospecializeinfer_call`, which reads `nodyncall`) | §8 |
| F2 | the 89: each a member of a cycle whose other member's code dispatches, or a caller of one (at least 11 callers) | §3; E-608, the evidence row, the design's rule 11, the ledger's 296 |
| **F3** | **julia 9f91f7c2b1:** `split_result_flags` reads a semi-concrete case's result (`ir_result_type` of its code, which `semiconcrete_result_item` inlines) beside the instance's, and a concrete result the inliner does not put in place (`may_inline_concrete_result` false) by its edge's result. Gate n116 gains the review's p2 shapes (`Semi116`, `Prop116`, `Conc116`, `Wide116`); the review's p2 on the fix: `Semi` named disjoint and flagged disjoint (and asserted, the instance's), `Wide` named nothing and flagged asserted (`logs/p2_split-q8.log`) | `logs/check-q8.log` |
| F4, F5, F6 | open issues 298 (a member without a record joins by the merged bits), 299 (a session's undecided row read as nothing below), 300 (the end-of-check reading one pass, the shares not computed again); compiler §3.4's sentence on order weakened to what is shown | the design repository |
| F7 | gate n113 allows only a statement with constant frames in one order and none in the other, at an equal answer | `../gates/n113_marking_order.jl` |
| F8 | compiler C-189 (an operation's or declared call past its cases: no fault in §2.7, counted by `nodyncall`); its expected failure, gate n115 (3) | the reference |
| F11 | open issue 288 names the `!==(::Any, ::Nothing)` class (facts leaves it uninferred, a run-time site; the record and the code read the builtin) | the design repository |
| F12 | W-192's row: the count of fully typed checks in one port session with move 4's measurement | the work queue |
| F13 | reader 1 and reader 4 on TraitWorld 929d206 (`t929`, `ENVS=929 shadow.sh`): line for line as on 96a41bb | `logs/shadow-*-t929.log` |
| F14 | the comparisons with `next` moved out of the evidence rows (E-604's, E-608's) into the registry | the design repository |

**The checks on 9f91f7c2b1** (the fix touches only the record's flags in a check, which the library's tests and the
suites do not read: neither was run again; the corpus and the gates run checks, so they exercise the new code):

| Check | Result | Log |
|---|---|---|
| the corpus; every gate; the 9 stage gates; n108 to n116 (`c3`) | 98 of 103 (X14, Y6, Z9, N13, N14); 147 of 148 (`n75`, open issue 289); 9 of 9; n108 to n116 pass | `logs/check-c3.log` |
| reader 4, the comparison set (`f3`) | 1,096 of 1,096 and 46 of 46, none the verifier alone; the record alone 4,392 | `logs/shadow-*-f3.log` |
| reader 4, the gates (`gf3`) | 17 of 17 and 9 of 9, none the verifier alone; the nine gates pass | `logs/shadow-gf3.log`, `logs/check-gf3.log` |
| reader 1, the comparison set | as on 3e65f9e96e, every line in I1's direction named | the same |
| the four trimmed builds (`m2`) | 0 errors, outputs and PNGs equal; table 4,883,808, report 7,517,440, plot 7,130,752, ode 6,786,920 bytes: +5,976, +14,888, +15,624, +2,112 against 3e65f9e96e, though the fix changes nothing a build keeps (a check's record only): a difference between two builds of the system image, as open issue 292 records for a check, not attributed | `logs/m-builds-m2.log` |
