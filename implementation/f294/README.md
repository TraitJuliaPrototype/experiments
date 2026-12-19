# Open issue 294's rule: a lookup that does not cover its call, settled for its cases (W-192, before FT-A3 step (c))

A small stage before move 3's step (c), from [the Opus review of FT-A3 (b)](../../../writeup/reviews/2026-12-19-fta3b.md),
F2. By one Opus agent, no further agent. The registry's E-604 and E-605.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `f294` | `next` 2f63aac852 | `wt/f294-julia` (seeded from `julia-next` by `wt/f294-seed.sh`; `seedcheck.sh --fix`: 17 manifests fixed; `julia-next` 0 findings after) |
| julia, a second build of the same source | (detached at `f294` 5ea522da68) | — | `wt/f294-julia-b` (seeded from `wt/f294-julia` by `wt/f294-seed-b.sh`, every image stage built again: `wt/f294-b-run.sh`) |
| TraitWorld | — (no change) | `unified` 929d206 (the gates, the reports); 96a41bb (the shadow) | the workspace's `TraitWorld`; `wt/f294-tw96` (detached at 96a41bb, the last library with reader 12's shadow) |
| TraitDifferentialEquations | — (no change) | `unified` 21797a5 | `wt/f294-tde` (detached; its `Project.toml` names `../../TraitWorld`, not committed) |
| experiments | `f294` | `main` ab26972e | `wt/f294-exp` (this directory; gates n110, n111) |
| writeup | `f294-writeup` | `main` 977b887 | `wt/f294-writeup` |

## How to run

On compute nodes (`tools-local/onnode.sh`, QoS standby), from the workspace root. `JT` names the julia tree (the base:
`JT=julia-next`), `DEPOT` a depot of its own per tree and library.

```
DEPOT=wt/f294-depot tools-local/onnode.sh -c 8 -t 3:00:00 -- bash <this>/check.sh <label> corpus lib all 'wt:n10[89]_*' 'wt:n11[01]_*'
DEPOT=wt/f294-depot-sh tools-local/onnode.sh -c 4 -m 48G -t 1:30:00 -- bash <this>/shadow.sh <label> cprows session rows tablecore odecore
SHADOW=1 LIB=wt/f294-tw96 DEPOT=wt/f294-depot-sh tools-local/onnode.sh -c 8 -t 1:30:00 -- bash <this>/check.sh g<label> 'n9_*' 'n74_*' 'n8[345]_*' 'n95_*' 'n101_*'
DEPOT=wt/f294-depot tools-local/onnode.sh -c 4 -m 32G -t 1:00:00 -- bash <this>/probes.sh <label> reports faults
python3 <this>/compare.py logs/faults-b0.tsv.gz logs/faults-<label>.tsv logs/keys-<label>.tsv
VERIFY=<this>/logs/keys-<label>.tsv DEPOT=wt/f294-depot tools-local/onnode.sh -c 4 -m 32G -t 1:00:00 -- bash <this>/probes.sh <label> verify
python3 ../fta3b/reader12class.py logs/shadow-{cprows,rows,session}-<label>.log logs/shadow-g<label>.log
(cd logs && python3 ../r12diff.py <base logs,…> <new logs,…>; python3 ../r1diff.py cprows session rows tablecore odecore)   # line by line
tools-local/onnode.sh -c 8 -m 48G -t 2:00:00 -- bash <this>/mbuilds.sh <label>
tools-local/onnode.sh -c 8 -m 48G -t 2:00:00 -- bash <this>/suites.sh <label>
bash <this>/debug/n74cb.sh <julia tree> <depot> <label>; bash <this>/debug/n74codes.sh <julia tree> <depot> <label>
```

Each writes `logs/<what>-<label>.log`; a preempted job is run again with the same label. `faults-*.tsv` are kept gzipped.

## 1. The optimizer's rule, as Julia's inliner applies it

The place: `Compiler/src/ssair/inlining.jl`, `compute_inlining_cases` (the cases), `analyze_method!` (a match's case),
`handle_cases!` (the split), `ir_inline_unionsplit!` (the rest).
- **The cases.** For a lookup (`MethodMatchInfo`, one split; `UnionSplitInfo`, one per member of a union; through a
  `ConstCallInfo`), split by split, match by match:
  - a split flagged ambiguous: no cases at all, the call stays a dynamic call;
  - a match with known static parameters (`validate_sparams`: no `TypeVar`, no vararg) whose `spec_types <: method.sig` is
    a case, where `handle_any_const_result!` makes an item of it (inlined, invoked, a constant);
  - one fully covering match with unknown static parameters is revisited after the others (`allow_typevars`), where it is
    the only such match;
  - any other match makes `handled_all_cases` false.
  - A match that does not cover is a case only where its `spec_types` is a `DataType` of the call's length without a
    vararg tail and its method takes the call's arguments (`analyze_method!`); every case of a split must have a
    `DataType` signature (`handle_cases!`, else the whole call stays dynamic).
- **`fully_covered`**: every split has a match that fully covers it.
- **The rest:**
  - `handled_all_cases`, `fully_covered`: the cases, the last one unconditional;
  - `handled_all_cases`, not `fully_covered`: the cases tested by `isa`, and in the rest `Core.throw_methoderror(f,
    args…)` and an unreachable return (`ir_inline_unionsplit!`, the branch `elseif !fully_covered`). **Nothing is left to
    dispatch.** A split with no match is part of that rest (Base's `memoryref` at a union of a `MemoryRef` and a
    `Vector`: one split's match, the other split none);
  - not `handled_all_cases`: only the cases at dispatch tuples stay, and the rest is the dynamic call.
- **The edge.** For a lookup that does not cover its call, inference's `MethodMatchInfo` adds the method table's edge at
  the uncovered signature (`stmtinfo.jl`, `_add_edges_impl`: `info.atype, Core.methodtable`; for a union split, each
  split's). A method defined later that meets the signature ends the code. The inliner's own comment says so ("we will
  emit an inline MethodError in this case, but that info already came inference, so we must already have the uncovered
  edge for it").
- **What inference cannot see before the optimizer:** whether `handle_any_const_result!` makes an item of a match that
  passes the static tests (`compileable_specialization` returning `nothing`). That is the same for rule 4's covering
  lookups: the optimizer's half of `nodyncall` catches it.

**As the review describes it:** yes. Where every match is a case, the code is the cases and `MethodError` in the rest.

## 2. The change (julia `f294` 5ea522da68)

- **`lookup_cases_settle`** (`inlining.jl`, beside `compute_inlining_cases`): the rule above on a lookup that does not
  cover, as inference and the record read it before the optimizer. Every match of every split a case by the static
  tests (`lookup_match_case`: `validate_sparams`, `spec_types <: method.sig`, the method takes the call's arguments, a
  `DataType` signature of the call's length without a vararg tail), no split ambiguous.
- **Inference's half of `nodyncall`** (`abstractinterpretation.jl`, `abstract_call_gf_by_type`): an ambiguous lookup
  still clears it; a lookup that does not cover clears it only where `lookup_cases_settle` fails; a call that only raises
  clears nothing, as before. `nothrow` is still false and `MethodError` still joins the exception type.
- **The record's rule 5** (`callrecord.jl`, `lookup_kind`): a lookup that does not cover is *a fact* where
  `lookup_cases_settle` holds, else left to dispatch. A union split with a part no method takes, or a part that does not
  cover, likewise (it was left to dispatch whenever some part had no method). Rules 6 and 7 as before (a match with
  unknown static parameters leaves the call to dispatch: C-187). The targets are unchanged (each match's).
- **The optimizer's half** (`facts.jl`, `note_dynamic_calls!`): no change of code. `Core.throw_methoderror` is a builtin
  not in its list, typed `Union{}`, in a block that ends unreachable, so a raising rest was never a dynamic call there;
  a dynamic call the inliner leaves (a match it could not make a case of) still clears the bit. Its comment now says so.
- **The verifier** needs no change (read): `verify_no_method` (`verifytrim.jl`) takes a `Core.throw_methoderror` where a
  method applies at the statement's types as the rest of a split, no fault.

## 3. The runs

| Run | Trees | What | Result | Log |
|---|---|---|---|---|
| `b0`, `gb0` | julia `next` 2f63aac852 (`julia-next`), TraitWorld 96a41bb | E-600's shadow over the comparison set, the base | as fta3b's `s3`, `g3` in every class count | `logs/shadow-*-b0.log`, `logs/shadow-gb0.log`, `logs/run-*-b0.log` |
| `b0` | julia `next`, TraitWorld 929d206 | E-601's reports; the faults per code instance (E-605) | §5, §6 | `logs/reports-b0.log`, `logs/faults-b0.tsv.gz` |
| `q1` | julia `f294` 5ea522da68 | the stage's gates n108 to n111 | n111 failed on a precompile at `Any` (the gate, fixed: its programs at dispatch tuples, its functions owner-only in a module that declares facts) | `logs/check-q1.log` |
| `c1` | julia `f294`, TraitWorld 929d206 | the corpus, the library's files, every gate, the stage's gates | §7 | `logs/check-c1.log`, `logs/c1.out` |
| `f1`, `gf1` | julia `f294`, TraitWorld 96a41bb | the shadow over the comparison set | §4 | `logs/shadow-*-f1.log`, `logs/shadow-gf1.log` |
| `f1` | julia `f294`, TraitWorld 929d206 | the reports; the faults; their verification | §5, §6 | `logs/reports-f1.log`, `logs/faults-f1.tsv.gz`, `logs/keys-f1.tsv`, `logs/verify-f1.txt` |
| `m1` | julia `f294`, the demo environment | the four trimmed builds | §7 | `logs/m-builds-m1.log` |
| `s1` | julia `f294`, TraitWorld 929d206, TDE 21797a5 | the ODE port's suite | §7 | `logs/suites-s1.log`, `logs/tde-s1.log` |
| debug | julia `f294`, `wt/f294-julia-b`, `next` | gate n74's ODE program with callbacks (§4.4) | 2 faults on both builds of `f294`, 0 on `next` | `logs/debug-n74cb-*.log`, `logs/debug-n74codes-*.txt` |

All one thread, one run each, on csp14c01 to csp14c03.

## 4. E-604: the record, the bits and the code agree

### 4.1 The gates

- **n111** (new, `../gates/n111_uncovered_lookup.jl`): owner-only functions of a module that declares facts (a call at
  `Any` is a fact), called from methods in a fully typed mode at an element of a `Vector{Any}`:
  - two cases, the rest raising: `nortsite` and `nodyncall` set, the row *a fact* with the two cases as targets, the
    optimized code the cases and `Core.throw_methoderror`, no call of `g` left; the same in plain code, with a record
    made on demand at the plain policy;
  - a union split whose `String` part no method takes: the same;
  - a match with unknown static parameters (`h(::Vector{T}) where T`): `nodyncall` cleared, the row left to dispatch
    (`CRF_SPARAMS`), a call of `h` left in the code;
  - five methods at `Any`, more than inference splits: a fault (a run-time site by facts), the row not settled, a call
    of `k` left;
  - the edge: defining `g(::String)` ends the code; compiled again, three cases, still settled.
  - On `julia-next` it fails at its first assertion (`nodyncall` cleared).
- **n110** flipped: `RT12b` fully typed in a session (`isfullytyped(r; session = true)`, no session site); a new program
  `RT12c` (`h(::Vector{T}) where T` beside `h(::Int)`, at an element of a `Vector{Any}`) names `h(::Any)` a call left to
  run time, at its line, its root cause the element of the `Vector{Any}` the loop iterates.

### 4.2 Reader 12, the classifier (`../fta3b/reader12class.py`)

98 entries on both; the walk the same library (96a41bb), so its sites are the same.

| | Base (`b0`, `gb0`) | Rule (`f1`, `gf1`) |
|---|---|---|
| the walk; the record; both; root causes alike | 164; 166; 77; 71 | 164; **134**; 77; 71 |
| W1, W2, W3, W4, W5 (the walk alone) | 64, 10, 2, 10, 1 | 64, 10, 2, 10, 1 |
| **R1** a lookup that does not cover | **18** | **0** |
| **R2** the walk at its bound | **31** | **17** |
| R3 the instances the code's edges name | 40 | 40 |
| C1, C2, C3 (root causes) | 2, 3, 1 | 2, 3, 1 |
| unclassified | 0 | 0 |

- **Gone: 32 lines, each a lookup that does not cover its call with every match a case.** R1's 18 (`RT12`'s
  `hidden(::Any)`, `RT12b`'s `g(::Any)`, gate n95's `width(::Any)` 4, Base's `memoryref` at the union in
  `_copyto_impl!` 12), and 14 of R2's: TraitMakie's `px(::Any, ::Float64)` 6 and `py(::Any, ::Float64)` 6 in
  `drawaxis!` (one method each, `@inline`, at a `Transform2D` the session types `Any`), TraitCSV's
  `fillcolumn(::Any, …)` 2 in `readtable` (one method). R2 is decided by the entry (its walk at 400 signatures, the
  review's F3), so those 14 were never R1's by the classifier; by the line they are the same rule.
- **Nothing else changed:** every other class's count; line by line (`r12diff.py`), 17 distinct lines of the base, 32
  in all, and no line of the rule's run that the base lacks.

### 4.3 Readers 4 and 1

- **Reader 4** (the verifier in a check, every record of the reach): no line in I1's direction on either build but
  `ODECore`'s asserted result (open issue 287), as before. The record names fewer that the verifier does not:
  `ODECore` 4,839 to 4,380; `RT12`, `RT12b` 3 to 0 (the sets by use the record had named); the gates' programs 42 to 8.
  The corpus 44 of 44 and 40 of 40, `TableCore` 3 of 3, CP rows 2 of 2, as before; reader 5 alike.
- **Reader 1** (the code's bits against the rows), the lines over every log: in I1's direction (a bit cleared, no row
  that says so) 1,988 to 1,997, the other way 218 to 195. The nine more are of two classes the design names:
  - *a recursion cycle* (rule 11, B6), 2: Base's `modulesof!(::Set{Module}, ::TypeVar)` in `TableCore`'s and
    `ODECore`'s checks. Its own row is now settled (two cases, `TypeVar` and `Type`, and `MethodError`); its bit is the
    cycle's, which shares a member's fault. The rule-5 row explained it before by accident.
  - *a call that only raises*, 7 net: the instance `setproperty!(::Dynamic{StepView}, ::Symbol, ::Bool)`, its callers
    (`_sync_out!`, `step_affect!`, `step_event_*`) and the frames of `_not_declared`, `_declared_const`. Their bits are
    cleared by `_runtime_site`'s dynamic call reached only on a path that raises (`_declared_const` always throws), which
    inference merges into the caller and compiler §2.7 counts as no fault; the record follows §2.7. Before, the
    instance's `convert` at the field types' union (rule 5) cleared the bit, and the rule-5 row said so.
  - Neither is a call the code dispatches on a path that returns that the record misses.

### 4.4 Gate n74's ODE program with callbacks: what the program check compiles changes

- **What:** its program check (`gf1`, and `debug-n74cb-f1.log` with the record on and off) names 2 "no method" faults
  in Base's `convert(::Type{Union{Nothing, Tsit5Steps{Float64}}}, ::Bool)` and `(…, ::Float64)` (`some.jl:35`), counted
  (Base's code in a plain package), not refused; the record names both (reader 4: verifier 2, record 2, both 2). On
  `next` it names none. Gate n74 passes on both.
- **Not the build's luck (open issue 292's), on this evidence:** a second build of the same source
  (`wt/f294-julia-b`, every image stage built again) gives the same 2 (`debug-n74cb-f1b.log`); four builds of `next` and
  its head gave 0 (E-602, `b0`).
- **The trigger, located (`debug/n74codes.jl`):** the rule sets `nodyncall` in the widened code of ODECore's
  `@nospecializeinfer` constructors `ContinuousCallback(::Any, ::Any[, ::Any])`, `DiscreteCallback(::Any, ::Any)` and
  their keyword body (on `next` cleared, by rule 5 at an uncovered lookup). A closed build invokes such a method at its
  widened signature where that code leaves nothing to dispatch (rule 10, `closed_nospecializeinfer_call`), so the
  check now takes the widened instances where `next` inferred the exact ones (`ContinuousCallback(::typeof(cross_c),
  ::typeof(cross_a))`, …). The check's code then differs: `_sync_out!` is inlined into its callers and its call
  `setproperty!(view, :u_modified, true)` is compiled as an `invoke` of the instance at `::Symbol`, not inlined from the
  constant's frame; the instance's assignment at any field reaches the `convert` at the union, whose `MethodError` rest
  the verifier names. 34 code instances more, 13 fewer of 8,298.
- **What it is:** rule 10 now reads the code as it is compiled, and so takes the widened instance more often; the four
  trimmed builds are smaller for it (§7). The constant's frame given up at `_sync_out!` is open issue 292's case (the
  check's inference of this call depends on what else it inferred first; there the build, here rule 10's choice). Not
  repaired at the case: recorded in open issue 292.

## 5. E-601's reports

`logs/reports-b0.log` against `logs/reports-f1.log`: two lines differ.
- `RT12`: `hidden(::Any)` is no longer a session site (owner-only, two methods, every match a case); `g(::Any)` stays
  one (exported, so no fact signature: a run-time site by facts). Session sites 2 to 1.
- `RT12b`: fully typed in a session (`isfullytyped(r; session = true)` true), no session site.
- Nothing else: every other site, root cause, pirate and "no method" line equal.

## 6. E-605: fully typed mode's faults and checks in a session

`faults.jl` after the comparison set's session programs (the corpus' rows, the CP rows, the two session programs), every
code instance of the session (Julia's owner, valid now):

| | Base | Rule |
|---|---|---|
| code instances | 90,448 | 90,409 |
| compiled by facts; of a method in a fully typed mode, by facts | 1,236; 158 | 1,236; 158 |
| **checks** (code that starts with fully typed mode's check: a fault) | **11** | **11** |
| `nortsite` cleared | 986 | 986 |
| **`nodyncall` cleared** | **16,906** | **16,350** |

- **The checks do not change:** the 11 faults are the same instances (corpus rows U1, U9, Z1, N10, CP1, CP3), each with
  a run-time site or a call left to dispatch the rule keeps.
- **556 fewer bits cleared,** most of them in Base's and the standard libraries' plain code (the system image is built
  with the rule). 531 instances (547 code instances) both lists hold have `nodyncall` set on the rule and cleared on the
  base; none the other way; no `nortsite` differs.
- **Nothing lost in I1's direction** (`faults.jl verify`, `logs/verify-f1.txt`): each of the 547 code instances
  re-derived at its policy (`typeinf_ircode`, its own method, the optimizer's passes) leaves **no call on a path that
  returns** (a generic call, `_apply_iterate`, `invokelatest`, an `invoke` not resolved). 379 hold a `MethodError` rest;
  168 none (their bit follows a callee's); one holds an `invoke` resolved at a signature (`notify_error`).

## 7. The checks

| Check | Trees | Result | Log |
|---|---|---|---|
| the must-refuse corpus | julia `f294` 5ea522da68, TraitWorld 929d206 | 98 of 103; the expected X14, Y6, Z9, N13, N14 | `logs/check-c1.log` |
| the library's 26 files | the same | 26 of 26 | the same |
| every gate (the workspace's `run_all.sh`) | the same | 144 of 146: `n75_load_compiles` (open issue 289, as on the base) and the workspace's `n110_session_sites`, which asserts the rule's old count (flipped on this branch); the 9 stage gates pass | the same |
| the stage's gates | the same | n108, n109, n110 (flipped), n111 pass | the same |
| the four trimmed builds | julia `f294`, the demo environment (TraitWorld 929d206, TDE 21797a5, TraitMakie 1888698, TraitTables e1ec1f4) | 0 errors each; every output equal to the session's, PNGs equal; the binaries 1,144 to 14,088 bytes smaller than the review's `r1` on 2f63aac852 (table 4,876,976, report 7,502,936, plot 7,112,904, ode 6,786,248) | `logs/m-builds-m1.log` |
| the ODE port's suite (`Pkg.test`) | julia `f294`, TDE 21797a5 with TraitWorld 929d206 | passes (68 s) | `logs/suites-s1.log`, `logs/tde-s1.log` |

## 8. Choices (mine)

- **One predicate, stated on the static tests,** beside the inliner's own, read by inference and the record; the
  dynamic part of the inliner's rule (`compileable_specialization`) left to the optimizer's half, as for rule 4.
- **Rule 7 kept:** any match with unknown static parameters leaves the call to dispatch in the record (C-187), so a
  lookup that does not cover and has such a match is left to dispatch in the record and the bits alike, though the
  inliner may revisit a lone covering one in another split.
- **`spec_types <: method.sig`** tested at a lookup that does not cover only; at a covering one it stays C-187's.
- **A union split with a part no method takes** read by the same predicate over every split (it was left to dispatch).
- **Gate n111** on owner-only functions of a module that declares facts, so that a call at `Any` is a fact and the
  rule shows by facts; `RT12c` the case where the inliner leaves a dynamic call.
- **Gate n74's program check** recorded, not repaired (§4.4).
