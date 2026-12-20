# Oracles: quick-next

Heads: julia b56b254372 (julia-next) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34

Run: 8 13.60 12.86 | julia b56b254372 (julia-next) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34 | gates | 17:53:10 all done (429 s) | # oracles quick-next 2026-12-19T17:55:38+01:00 csp14c01 job 4084319 load 13.93 14.46 13.87 | julia b56b254372 (julia-next) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34 | record | 17:59:21 all done (223 s) | # oracles quick-next 2026-12-19T18:04:03+01:00 csp14c01 job 4084792 load 13.62 13.57 13.74 | julia b56b254372 (julia-next) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34 | record | 18:07:47 all done (224 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (144 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 165 passed, 1 failed, 0 skipped (long) (429 s)
KNOWN(299, 308)              record   703 known; cases 34; (a) I1 below 317, I1 settled 386, code instances 2660637, dynamic calls 68360, invokes whose target's code is not kept 32926, named 67264, operation (compiler §2.7: no fault) 710, other direction: dynamic where the code dispatches nothing 9160, read 108146, records whose code is not kept 1271, targets whose code is not kept 4113, the oracle's own code (not read) 5888, with a record 109966; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (224 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 144 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/quick-next/corpus*`
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: KNOWN(289)

- 1 known; 429 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/quick-next/gates*`
- gates in force and stage gates: 165 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308)

- 703 known; 224 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/quick-next/record*`
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2660637, dynamic calls 68360, invokes whose target's code is not kept 32926, named 67264, operation (compiler §2.7: no fault) 710, other direction: dynamic where the code dispatches nothing 9160, read 108146, records whose code is not kept 1271, targets whose code is not kept 4113, the oracle's own code (not read) 5888, with a record 109966; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 21 s; a: 3099 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 10 s; a: 1951 read, 10 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2305 read, 10 in I1; b: 0 in I1
- app-table: exit 0 11 s; a: 2351 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 6 s; a: 1158 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1805 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 2487 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 889 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1062 read, 21 in I1; b: 0 in I1
- corpus: exit 0 204 s; a: 12112 read, 21 in I1; b: 0 in I1
- cprows: exit 0 14 s; a: 3896 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 9 s; a: 1508 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 2351 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 640 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 780 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 5 s; a: 780 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2124 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2451 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2399 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 11 s; a: 2473 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 619 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2332 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 11 s; a: 2396 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1814 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 10 s; a: 2309 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 54 s; a: 11948 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3401 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2322 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 2316 read, 13 in I1; b: 0 in I1
- odecore: exit 0 110 s; a: 19405 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 10 s; a: 2380 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 25 s; a: 6409 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 6 s; a: 893 read, 32 in I1; b: 0 in I1
- w195a-p309: exit 0 6 s; a: 981 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …

