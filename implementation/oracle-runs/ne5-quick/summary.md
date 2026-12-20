# Oracles: ne5-quick

Heads: julia f5889f50ce (wt/ne3-julia) TraitWorld 333f358 experiments 20d688b9 vanilla 45b6d15e34

Run: # oracles ne5-quick 2026-12-20T14:43:07+01:00 csp14c02 job 4094585 load 6.19 4.68 4.31 | julia f5889f50ce (wt/ne3-julia) TraitWorld 333f358 experiments 20d688b9 vanilla 45b6d15e34 | corpus gates record | 14:54:15 all done (668 s)

```
FAIL                         corpus   2 unexpected; rows: 156 of 163 pass; 6 expected failures of a deviation row (exit 0) (80 s)
FAIL                         gates    3 unexpected; gates in force and stage gates: 170 passed, 4 failed, 0 skipped (long) (588 s)
KNOWN(299, 308)              record   647 known; cases 34; (a) I1 below 268, I1 settled 379, code instances 2663761, dynamic calls 70224, invokes whose target's code is not kept 36882, named 69161, operation (compiler §2.7: no fault) 684, other direction: dynamic where the code dispatches nothing 10192, read 140191, records whose code is not kept 9541, targets whose code is not kept 5073, the oracle's own code (not read) 5865, with a record 159788; (b) reader 4: both 1280, checks 548, record 5758, record-only 4478, verifier 1280, verifier-only 0; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4379, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (258 s)
```

## corpus: FAIL

- 2 unexpected; 80 s; logs `/p/projects/coen/julia-trait-bound/wt/ne5-exp/implementation/oracle-runs/ne5-quick/corpus*`
- rows: 156 of 163 pass; 6 expected failures of a deviation row (exit 0)
- **Unexpected (2):**
  - `Q20 FAIL`
  - `RS5 XFAIL (T-203)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: FAIL

- 3 unexpected; 588 s; logs `/p/projects/coen/julia-trait-bound/wt/ne5-exp/implementation/oracle-runs/ne5-quick/gates*`
- gates in force and stage gates: 170 passed, 4 failed, 0 skipped (long)
- **Unexpected (3):**
  - `FAIL n130_box_member_session.jl (exit 1)`
  - `FAIL n131_box_member_build.jl (exit 1)`
  - `FAIL n132_const_result_asserted.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308)

- 647 known; 258 s; logs `/p/projects/coen/julia-trait-bound/wt/ne5-exp/implementation/oracle-runs/ne5-quick/record*`
- cases 34; (a) I1 below 268, I1 settled 379, code instances 2663761, dynamic calls 70224, invokes whose target's code is not kept 36882, named 69161, operation (compiler §2.7: no fault) 684, other direction: dynamic where the code dispatches nothing 10192, read 140191, records whose code is not kept 9541, targets whose code is not kept 5073, the oracle's own code (not read) 5865, with a record 159788; (b) reader 4: both 1280, checks 548, record 5758, record-only 4478, verifier 1280, verifier-only 0; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4379, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 53 s; a: 10276 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 35 s; a: 8635 read, 10 in I1; b: 0 in I1
- app-report: exit 0 39 s; a: 9680 read, 10 in I1; b: 0 in I1
- app-table: exit 0 26 s; a: 4897 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 6 s; a: 1163 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 7 s; a: 1806 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 2491 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 6 s; a: 894 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1072 read, 21 in I1; b: 0 in I1
- corpus: exit 0 106 s; a: 14634 read, 21 in I1; b: 0 in I1
- cprows: exit 0 23 s; a: 3904 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 9 s; a: 1517 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 2348 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 649 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 783 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 783 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 9 s; a: 2124 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2447 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2403 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 11 s; a: 2473 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 622 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2335 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 10 s; a: 2400 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 7 s; a: 1826 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 10 s; a: 2316 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 55 s; a: 11951 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3406 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2324 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 2316 read, 13 in I1; b: 0 in I1
- odecore: exit 0 130 s; a: 23490 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 18 s; a: 2388 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 37 s; a: 8672 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 4 s; a: 583 read, 3 in I1; b: 0 in I1
- w195a-p309: exit 0 4 s; a: 583 read, 3 in I1; b: 0 in I1
- Known, 299 (222): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (425): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …

