# Open issue 294's rule: a lookup that does not cover its call, settled for its cases (W-192, before FT-A3 step (c))

A small stage before move 3's step (c), from [the Opus review of FT-A3 (b)](../../../writeup/reviews/2026-12-19-fta3b.md),
F2. By one Opus agent, no further agent. The registry's E-604 and E-605. The first rule (julia 5ea522da68) was reviewed
before the merge ([the Opus review of the rule](../../../writeup/reviews/2026-12-19-f294.md), E-607, `../f294-review/`):
it read settled a call at a signature the session cannot invoke (F1), and rule 4 had the same gap (F3). The rule as fixed
(julia 69996fbfb2) is §1 and §2; the runs of both builds are §3 to §7.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `f294` (5ea522da68, then 69996fbfb2) | `next` 2f63aac852 | `wt/f294-julia` (seeded from `julia-next` by `wt/f294-seed.sh`; `seedcheck.sh --fix`: 17 manifests fixed; `julia-next` 0 findings after) |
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
`resolve_todo` and `compileable_specialization` (inlined or invoked), `handle_cases!` (the split), `ir_inline_unionsplit!`
(the rest).
- **The cases.** For a lookup (`MethodMatchInfo`, one split; `UnionSplitInfo`, one per member of a union; through a
  `ConstCallInfo`), split by split, match by match:
  - a split flagged ambiguous: no cases at all, the call stays a dynamic call;
  - a match with known static parameters (`validate_sparams`) whose `spec_types <: method.sig` is a case where
    `handle_any_const_result!` makes an item of it: the callee's constant (`ConstantCase`: a concrete result with an
    inlineable constant, a constant-propagated or volatile result that is a constant with foldable, nothrow effects,
    cached code with a constant result), the callee inlined (`InliningTodo`), or an invocation (`InvokeCase`,
    `compileable_specialization`);
  - `compileable_specialization`, outside a closed build, invokes the match's compileable signature
    (`get_compileable_sig`; `jl_isa_compileable_sig` refuses an argument type that is not concrete, but for a
    `@nospecialize` argument at its declared type, a type or a function argument the method does not call). A signature
    at an abstract type or a set has none, so where the callee is not inlined there is no item, and `handled_all_cases`
    is false. A closed build invokes the instance at the call's own types (`closed_build`); an interpreter that asks for
    no compileable signatures (`compilesig_invokes` false) likewise;
  - one fully covering match with unknown static parameters is revisited after the others, where it is the only one;
  - a match that does not cover is a case only where its `spec_types` is a `DataType` of the call's length without a
    vararg tail and its method takes the call's arguments (`analyze_method!`); every case of a split must have a
    `DataType` signature (`handle_cases!`).
- **`fully_covered`**: every split has a match that fully covers it.
- **The rest:**
  - `handled_all_cases`, `fully_covered`: the cases, the last one unconditional;
  - `handled_all_cases`, not `fully_covered`: the cases tested by `isa`, and in the rest `Core.throw_methoderror(f,
    args…)` and an unreachable return (`ir_inline_unionsplit!`, the branch `elseif !fully_covered`). **Nothing is left to
    dispatch.** A split with no match is part of that rest (Base's `memoryref` at a union of a `MemoryRef` and a
    `Vector`);
  - not `handled_all_cases`: only the cases at dispatch tuples stay, and the rest is the dynamic call; a covering lookup
    whose one match is no case is the dynamic call.
- **A splat of unknown length** is looked up at a vararg signature; the inliner never splits it (`call_sig` refuses a
  vararg argument type; `inline_apply!` rewrites only a splat of known length).
- **The edge.** For a lookup that does not cover its call, inference's `MethodMatchInfo` adds the method table's edge at
  the uncovered signature (`stmtinfo.jl`, `_add_edges_impl`). A method defined later that meets it ends the code.
- **What inference cannot see before the optimizer:** only whether the inliner inlines a callee. The refusal of a match at
  a signature that is not compileable is static: the method, the signature and the static parameters (the review, F1).

**As the review of FT-A3 (b) describes it:** yes, where every match is a case. The first rule left out the
compileability of a match in a session (the review of the rule, F1).

## 2. The change (julia `f294` 5ea522da68, 69996fbfb2)

- **`lookup_cases_settle(info, interp)`** (`inlining.jl`, beside `compute_inlining_cases`): the rule above, read before
  the optimizer. Every match of every split a case (`lookup_match_case`):
  - static parameters known, `spec_types <: method.sig`, the method takes the call's arguments;
  - where the cases are tested (a lookup that does not cover, or more than one match), a `DataType` signature of the
    call's length without a vararg tail;
  - code that runs it without dispatch: the callee's constant (the call's `ConstCallInfo` results, or a match's cached
    code with a constant result), or, outside a closed build and for an interpreter that asks for compileable signatures,
    `get_compileable_sig(method, spec_types, sparams) !== nothing`.
  - No split ambiguous, no lookup at a vararg signature. The interpreter's mode tells a session from a closed build
    (`closed_build`, `methods_final`).
  - **Its cost:** a match at an abstract signature that the session inlines (the review's p1 S2i) counts as no case,
    the safe direction.
- **The record** (`callrecord.jl`, `lookup_kind`): rule 4 (a covering lookup) and rule 5 (one that does not cover, and a
  union split with a part no method takes) read the predicate: *a fact* where it holds, else left to dispatch. Rules 6
  and 7 as before (C-187). The targets are unchanged.
- **Inference's half of `nodyncall`** (`abstract_call_gf_by_type`): an ambiguous lookup clears it; a lookup that does not
  cover clears it where the predicate fails (so a match at an abstract signature in a session clears it, as on `next`);
  a call that only raises clears nothing. **At a covering lookup inference clears nothing, as before** (mine): where the
  call stays dynamic the optimizer's half clears the bit (the review's p2 RV), and clearing it in inference would clear
  it for a covering call the session inlines at an abstract signature (the review's S2ci; `getproperty(x, f)` at `Any` is no example: it has more methods than inference splits, p1b S11), so the bits would be wider than
  the code. Rule 4's fix is the record's.
- **The optimizer's half** (`facts.jl`, `note_dynamic_calls!`): no change of code. `Core.throw_methoderror` is a builtin
  not in its list, typed `Union{}`, in a block that ends unreachable; a dynamic call the inliner leaves still clears it.
- **The verifier** needs no change (read): `verify_no_method` (`verifytrim.jl`) takes a `Core.throw_methoderror` where a
  method applies at the statement's types as the rest of a split, no fault.

## 3. The runs

| Run | Trees | What | Result | Log |
|---|---|---|---|---|
| `b0`, `gb0` | julia `next` 2f63aac852 (`julia-next`), TraitWorld 96a41bb | E-600's shadow over the comparison set, the base | as fta3b's `s3`, `g3` in every class count | `logs/shadow-*-b0.log`, `logs/shadow-gb0.log`, `logs/run-*-b0.log` |
| `b0` | julia `next`, TraitWorld 929d206 | E-601's reports; the faults per code instance (E-605) | §5, §6 | `logs/reports-b0.log`, `logs/faults-b0.tsv.gz` |
| `q1`, `c1`, `f1`, `gf1`, `m1`, `s1` | julia `f294` 5ea522da68 (the first rule) | the stage's gates; every check; the shadow; the reports, faults, verification; the trimmed builds; the ODE suite | reviewed (E-607): F1, F2 | `logs/*-q1*`, `*-c1*`, `*-f1*`, `*-gf1*`, `*-m1*`, `*-s1*` |
| `q2` | julia `f294` 69996fbfb2 (the fix) | the stage's gates n108 to n112; the review's probes p1, p2, p3, p5 (`probes2.sh`, `probe-p1.jl`) | §4.1, §4.5 | `logs/check-q2.log`, `logs/p*-fx.log` |
| `c2` | the fix, TraitWorld 929d206 | the corpus, the library's files, every gate, the stage's gates | §7 | `logs/check-c2.log`, `logs/c2.out` |
| `f2`, `gf2` | the fix, TraitWorld 96a41bb | the shadow over the comparison set | §4.2, §4.3 | `logs/shadow-*-f2.log`, `logs/shadow-gf2.log` |
| `f2` | the fix, TraitWorld 929d206 | the reports; the faults; their verification | §5, §6 | `logs/reports-f2.log`, `logs/faults-f2.tsv.gz`, `logs/keys-f2.tsv`, `logs/verify-f2.txt`, `logs/compare-f2.txt` |
| `m2`, `s2` | the fix | the four trimmed builds; the ODE port's suite | §7 | `logs/m-builds-m2.log`, `logs/suites-s2.log` |
| debug | the fix, `wt/f294-julia-b` (a second build of 5ea522da68), `next` | gate n74's ODE program with callbacks (§4.4); the kernels and the front end the fix names (§4.2); the splat (F6) | §4 | `logs/debug-*.log`, `logs/debug-n74codes-*` |

All one thread, one run each, on csp14c01 to csp14c03 (QoS standby).

## 4. E-604: the record, the bits and the code agree

### 4.1 The gates (the fix: n108 to n112 pass, `logs/check-q2.log`, `logs/check-c2.log`)

- **n111** (`../gates/n111_uncovered_lookup.jl`, a TraitWorld gate): owner-only functions of a module that declares
  facts, called from methods in a fully typed mode at an element of a `Vector{Any}`:
  - (1) two concrete cases, the rest raising: settled, bits set, code the cases and `Core.throw_methoderror`; the same in
    plain code;
  - (2) a union split whose `String` part no method takes: the same;
  - (3) a match with unknown static parameters, (4) more methods than inference splits: left to dispatch, a call left;
  - (5) matches at abstract signatures, `@noinline` (F1's shape): the session's record leaves the call to dispatch,
    `nodyncall` cleared, a call of `a` left; a program check's record settles it;
  - (6) a method at a set, `@noinline` (TraitCSV's `fillcolumn`): the session's record leaves it to dispatch, a call left;
  - (7) the edge: defining `g(::String)` ends the code; compiled again, three cases, settled.
  - On `next` it fails at (1) (`nodyncall` cleared); on 5ea522da68 (`wt/f294-julia-b`) at (5) (the record reads the call
    settled): `logs/gates-next.log`, `logs/gates-first.log`.
- **n112** (`../gates/n112_covering_lookup.jl`, new; rule 4): a covering `@noinline` match at `Integer`, called at an
  element of a `Vector{Integer}`: the session's record leaves it to dispatch, `nodyncall` cleared, a call left; a program
  check settles it. A covering match at a concrete signature, at a `@nospecialize` argument, with a constant result:
  settled, bits set, no call left. Fails on `next` and on 5ea522da68 at its first case (the record reads it settled).
- **n110** (flipped): `RT12b` fully typed in a session; `RT12c` (`h(::Vector{T}) where T`) names `h(::Any)`; `RA`
  (RT12b with `@noinline g(::Integer)`, `g(::AbstractFloat)`) names `g(::Any)`; `RV` (a covering `@noinline g(::Integer)`
  at a `Vector{Integer}`'s element) names `g(::Integer)`; each at its line, read from the gate's file. It fails on `next`
  at `RT12b` and on 5ea522da68 at `RA`; `RV`'s case is wrong on both (the review's p2 RV).

### 4.2 Reader 12, the classifier (`../fta3b/reader12class.py`)

98 entries; the walk the same library (96a41bb), so its sites are the same (164).

| | Base (`b0`, `gb0`) | First rule (`f1`, `gf1`) | Fix (`f2`, `gf2`) |
|---|---|---|---|
| the record; both; root causes alike | 166; 77; 71 | 134; 77; 71 | **92; 63; 57** |
| W1, W2, W3, W4, W5 (the walk alone) | 64, 10, 2, 10, 1 | 64, 10, 2, 10, 1 | 64, 10, 2, 10, 1 |
| **W6** below the front end's dispatched `_problem_of` (new class) | 0 | 0 | **14** |
| **R1** a lookup that does not cover | 18 | 0 | **0** |
| R2 the walk at its bound | 31 | 17 | **19** |
| R3 the instances the code's edges name | 40 | 40 | **0** |
| **R4** a covering lookup at a set the session dispatches (new class) | 0 | 0 | **10** |
| C1, C2, C3; unclassified | 2, 3, 1; 0 | 2, 3, 1; 0 | 2, 3, 1; 0 |

Line by line (`r12diff.py`), the fix against the base:
- **Gone, each a lookup whose every match is a case (rule 5), the code raising in the rest:** R1's 18 (`RT12`'s
  `hidden(::Any)`, `RT12b`'s `g(::Any)`, gate n95's `width(::Any)` 4, a constant result, and Base's `memoryref` at the
  union in `_copyto_impl!` 12), and TraitMakie's `px`, `py` in `drawaxis!` 12 (one concrete `@inline` method each).
- **Back:** TraitCSV's `fillcolumn(::Any, …)` 2 in `readtable` (R2), which the first rule dropped: one method at the set
  `CSVColumn`, not compileable at the set, not inlined; the session's code dispatches it (the review's p3).
- **New, R4, by rule 4 (F3), each a call the session's code dispatches** (`logs/debug-limits.log`,
  `logs/debug-odeproblem.log`: a dynamic call in the optimized code on the base and on the fix; the base's record read
  each settled):
  - TraitMakie's kernels at the field's trait `Positions`, `limits`, `barlimits`, `vlimits` in `datalimits(::Lines,
    ::Scatter, ::Bars, ::VLines)` 8: one covering `@specialize` match at a set, which its comment means to dispatch once
    ("one dispatch per call, then code per type");
  - ODECore's `ODEProblem` keyword body's call `_problem_of(f, unwrap(f), …)` (frontend.jl:71) 2, at `unwrap(f)` typed
    by the set `Callable{…}`: two covering matches at the set.
- **Gone with it, R3's 40, and 14 lines both named now the walk's alone (W6):** the frames below `_problem_of`'s call
  (`_problem_of` at the set, `_problem(::Any, …)`, `_core_function`, `_system`, `_mass_matrix`, `_is_identity`). The
  session reaches them by dispatch, at the run-time types; the record no longer reads the instances at the set, and the
  walk still reads them at the call's types (rule 8: a call left to dispatch reaches only what the code compiles through
  it). Root causes alike 71 to 57 are these 14.
- Nothing else. The classifier keys R4 on the line and W6 on the frame (each line checked by hand).

### 4.3 Readers 4 and 1

- **Reader 4** (the verifier in a check, every record of the reach): no line in I1's direction on any build but
  `ODECore`'s asserted result (open issue 287). A closed build settles F1's and F3's shapes, so the checks see no
  change but the record naming fewer the verifier does not: `ODECore` 4,839 (base), 4,380 (first rule), 4,388 (fix);
  `RT12`, `RT12b` 3, 0, 0; the gates' programs 42, 8, 8. The gates' programs' verifier 51 to 53 on both builds of `f294`:
  gate n74's ODE program with callbacks (§4.4, open issue 295), the record naming both.
- **Reader 1** (the code's bits against the rows), the lines over every log, stand-ins' numbers masked (`r1gross.py`):

  | | Base | First rule | Fix |
  |---|---|---|---|
  | in I1's direction (a bit cleared, no row that says so) | 1,988 | 1,997: 21 new, 12 gone | 1,993: 21 new, 16 gone |
  | the other way (a row that says so, the bit set) | 218 | 195: 4 new, 27 gone | 195: 4 new, 27 gone |

  - The 21 new in I1's direction are the same on both builds, of two classes:
    - *a recursion cycle* (rule 11), 2: Base's `modulesof!(::Set{Module}, ::TypeVar)` in `TableCore`'s and `ODECore`'s
      checks; in a check a closed build makes both its matches cases, so its own row is settled; the bit is the cycle's;
    - *a call that only raises*, 19: `_declared_const` (3), `_not_declared` (1), `setproperty!(::Dynamic{StepView},
      ::Symbol, ::Bool)` (2), `_sync_out!` (1), and in n74's ODE programs' checks `step_affect!`, `step_event_affect!` (2
      instances), `step_event_initialize!` (2), `step_initialize!`, each 2. `_declared_const` and `_not_declared` always
      throw (TraitWorld `src/dynamic.jl`); their `_runtime_site` is a dynamic call on a raising path, which inference
      merges into the callers' bits and compiler §2.7 counts as none.
  - Gone in I1's direction: `Core._callable_result` 11, `_declared_wider` 1 (their uncovered lookups now settled in a
    check), and on the fix 4 in the ODE programs' session code (`_jac_prototype`, `_mass_matrix(::All{…})`,
    `_undeclared_mass_matrix` 2), whose cleared bit a rule-4 row now explains.
  - New the other way, 4: `tsit5_advance!` 3, `rodas5_advance!` 1 ("a constant's frame", the record naming more).
  - Neither class is a call the code dispatches on a path that returns that the record misses.

### 4.4 Gate n74's ODE program with callbacks: open issue 295

- **What:** its program check names 2 "no method" faults in Base's `convert(::Type{Union{Nothing, Tsit5Steps{Float64}}},
  ::Bool)` and `(…, ::Float64)` (`some.jl:35`), counted, not refused; the record names both. On `next` none. The same on
  two builds of 5ea522da68 (`wt/f294-julia-b`, each image stage built again) and on the fix (`logs/debug-n74cb-fx.log`),
  with the record on and off: deterministic. Gate n74 passes.
- **Rule 10's account (`debug/n74codes.jl`):** the rule sets `nodyncall` on the widened code of ODECore's
  `@nospecializeinfer` callback constructors (`ContinuousCallback(::Any, ::Any[, ::Any])`, `DiscreteCallback(::Any,
  ::Any)`, their keyword body): a closed build keeps their matches' abstract types. So the check takes the widened
  instances (rule 10) where `next` infers the exact ones.
- **Not located:** why the check then gives up the constant's frame of `setproperty!(view, :u_modified, true)` at
  `_sync_out!` and invokes the instance at `::Symbol`, whose assignment at any field reaches the `convert` at the union.
  A precision regression of the program check; [open issue 295](../../../writeup/open-issues.md#5-implementation-and-measurements),
  not repaired at the case. The check holds 8,298 code instances on `next`, 8,319 on 5ea522da68, 7,362 on the fix.

### 4.5 The review's probes, before and after (`logs/p*-fx.log`; the review's `../f294-review/logs/p*-{next,f294}.log`)

| Shape | `next` | First rule | Fix |
|---|---|---|---|
| p1 S1, S2k, S4, S5b, S5u, S7, S9 (concrete, `@nospecialize`, three matches, a union of five, a union part no method takes) | record dynamic, bits cleared | settled, bits set, code cases and `throw_methoderror` | the same |
| **p1 S2, S2n** (abstract `@noinline` matches at `Any`) | record dynamic | **record fact; code a dynamic call** | **record dynamic, bits cleared** |
| **p1 S2c** (a covering abstract `@noinline` match: rule 4) | **record fact; code a dynamic call** | the same | **record dynamic** |
| p1 S2i (abstract matches, inlined) | record dynamic, bits cleared | settled, bits set | record dynamic, bits cleared (the cost: the code raises in the rest) |
| p1 S3, S5, S6, S8, S10 | dynamic | dynamic | dynamic |
| p1 S4s, p5 (a splat of unknown length) | inference's half cleared | inference's half set | **cleared; `lookup_cases_settle` false at the vararg signature** (`logs/debug-s4s-fx.log`) |
| p5 S2 (inference's half alone) | cleared | set | **cleared** |
| **p2 RA** (RT12b, abstract `@noinline` methods) | site `g(::Any)` | **fully typed in a session; code a dynamic call** | **site `g(::Any)`** |
| p2 RC (concrete `@noinline` methods) | site `g(::Any)` | fully typed in a session | fully typed in a session |
| **p2 RV** (a covering abstract `@noinline` method) | **fully typed in a session; code a dynamic call** | the same | **site `g(::Integer)`** |
| **p3** TraitReport's report program: session sites | 22, `fillcolumn` and `px`, `py` (6) among them | 15, `fillcolumn` gone | **20: `fillcolumn` back; `px`, `py` gone; `limits` 2, `barlimits`, `vlimits` new (rule 4, dispatched)** |

## 5. E-601's reports, and TraitReport's report program

- `logs/reports-b0.log` against `logs/reports-f2.log` (and `-f1`, the same): `RT12`'s `hidden(::Any)` is no longer a
  session site (owner-only, two concrete methods); `g(::Any)` stays one (exported: a run-time site by facts). `RT12b`
  fully typed in a session. Nothing else.
- TraitReport's report program (`w135/apps/report.jl`, the review's p3): 22 session sites on `next`, 20 on the fix. Gone
  `px`, `py` (6, the code raises in the rest); new the kernels' 4 calls at `Positions` (2 `limits`, `barlimits`,
  `vlimits`), which the session dispatches; `fillcolumn(::Any, …)` stays, as the code dispatches it.

## 6. E-605: fully typed mode's faults and checks, the bits

`faults.jl` after the comparison set's session programs, every code instance of the session (Julia's owner, valid now).
It measures the bits (`nortsite`, `nodyncall`) and the checks they insert, not the record: a record that reads settled a
call whose bit stays cleared (F1's class) is no change here (the review, F7).

| | Base | First rule | Fix |
|---|---|---|---|
| code instances | 90,448 | 90,409 | 90,460 |
| of a method in a fully typed mode, by facts | 158 | 158 | 158 |
| **checks** (code that starts with fully typed mode's check) | **11** | **11** | **11** |
| `nortsite` cleared | 986 | 986 | 986 |
| **`nodyncall` cleared** | **16,906** | **16,350** | **16,476** |
| set by the build where the base clears it (code instances) | — | 515 (547) | 425 (440) |
| cleared by the build where the base sets it | — | 0 | 0 |

- **The checks do not change:** the same 11 instances (corpus rows U1, U9, Z1, N10, CP1, CP3).
- **The bits lose nothing in I1's direction** (`faults.jl verify`, `logs/verify-f2.txt`): each of the fix's 440 code
  instances, re-derived at its policy (`typeinf_ircode`), leaves no call on a path that returns; 300 hold a `MethodError`
  rest, 140 follow a callee's bit. On the first rule 547, none with a call left. This nearly restates the optimizer's
  half, which requires as much for the bit to stay set.

## 7. The checks (the fix, julia 69996fbfb2, TraitWorld 929d206)

| Check | Result | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103; the expected X14, Y6, Z9, N13, N14 | `logs/check-c2.log` |
| the library's 26 files | 26 of 26 | the same |
| every gate (the workspace's `run_all.sh`, experiments `main` ab26972e, whose header the log names) | 144 of 146: `n75_load_compiles` (open issue 289, as on the base) and the workspace's `n110_session_sites`, which asserts the old count (this branch's replaces it); the 9 stage gates pass | the same |
| the stage's gates (this branch's `gates/` at 185f20da) | n108, n109, n110, n111, n112 pass | the same, `logs/check-q2.log` |
| the four trimmed builds (the demo environment: TraitWorld 929d206, TDE 21797a5, TraitMakie 1888698, TraitTables e1ec1f4) | 0 errors each; every output equal to the session's, PNGs equal; table 4,877,496, report 7,503,152, plot 7,114,720, ode 6,800,152 bytes (against the review of (b)'s `r1` on 2f63aac852: −624, −13,152, −12,272, +3,240) | `logs/m-builds-m2.log` |
| the ODE port's suite (`Pkg.test`) | passes (61 s) | `logs/suites-s2.log`, `logs/tde-s2.log` |

On the first rule (`c1`, `m1`, `s1`) the same, with every gate 144 of 146; its log's header named the workspace's
experiments ab26972e, whose `run_all.sh` it ran, while the stage's own gates were this worktree's (the review, F9).

## 8. Choices (mine)

- **One predicate, stated on the inliner's static tests,** beside the inliner's own, read by the record (rules 4 and 5)
  and inference's half (rule 5); the compileability of a match outside a closed build is among them (the review's F1,
  the main session's decision). Whether the session inlines a callee is the optimizer's; a match it inlines at an
  abstract signature counts as no case (the safe direction).
- **Inference's half at a covering lookup unchanged:** it clears nothing there; the optimizer's half clears the bit where
  the call stays dynamic. Clearing it in inference would clear it for every covering call the session inlines at an
  abstract signature.
- **Rule 7 kept:** a match with unknown static parameters leaves the call to dispatch (C-187).
- **`spec_types <: method.sig`** now tested at a covering lookup too (it was C-187's second clause).
- **A union split with a part no method takes** read by the same predicate.
- **The gates:** n111 a TraitWorld gate (a method at a set needs a trait); n112 for rule 4; n110's `RA`, `RV`.
- **The classifier's two classes** (R4 by the line, W6 by the frame), each line checked by hand.
- **Gate n74's program check** recorded as open issue 295, not repaired.
