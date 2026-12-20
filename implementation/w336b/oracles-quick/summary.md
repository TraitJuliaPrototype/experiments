# Oracles: oracles-quick

Heads: julia 269f81d4c9 (wt/w336-julia) TraitWorld 47e4f2b experiments 4ea5d14f vanilla 45b6d15e34

Run: # oracles w336b-quick 2026-12-20T19:05:26+01:00 csp14c02 job 4095763 load 12.39 9.16 8.52 | julia 269f81d4c9 (wt/w336-julia) TraitWorld 47e4f2b experiments 4ea5d14f vanilla 45b6d15e34 | corpus gates record sagc | 19:14:12 all done (526 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (76 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 178 passed, 2 failed, 0 skipped (long) (526 s)
KNOWN(299, 308)              record   703 known; NOT READ (code of a package image: 35718 invokes); cases 34; (a) I1 below 317, I1 settled 386, code instances 2659878, dynamic calls 69074, invokes whose target's code is not kept 35718, named 67967, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9951, read 130575, records whose code is not kept 8105, targets whose code is not kept 4874, the oracle's own code (not read) 5575, with a record 143421; (b) reader 4: both 1234, checks 464, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (244 s)
FAIL                         sagc     1 unexpected; 1 files against 0d77133d45: checked: 1 files; findings: 1 (exit 0) (61 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 76 s; logs `/p/projects/coen/julia-trait-bound/wt/w336b-exp/implementation/w336b/oracles-quick/corpus*`
- heads of this verdict: julia 269f81d4c9 TraitWorld 47e4f2b experiments 4ea5d14f
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: FAIL

- 1 unexpected; 526 s; logs `/p/projects/coen/julia-trait-bound/wt/w336b-exp/implementation/w336b/oracles-quick/gates*`
- heads of this verdict: julia 269f81d4c9 TraitWorld 47e4f2b experiments 4ea5d14f
- gates in force and stage gates: 178 passed, 2 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n141_member_union_build.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308)

- 703 known; 244 s; logs `/p/projects/coen/julia-trait-bound/wt/w336b-exp/implementation/w336b/oracles-quick/record*`
- heads of this verdict: julia 269f81d4c9 TraitWorld 47e4f2b experiments 4ea5d14f
- **Not read:** NOT READ (code of a package image: 35718 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2659878, dynamic calls 69074, invokes whose target's code is not kept 35718, named 67967, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9951, read 130575, records whose code is not kept 8105, targets whose code is not kept 4874, the oracle's own code (not read) 5575, with a record 143421; (b) reader 4: both 1234, checks 464, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 45 s; a: 8895 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 20 s; a: 5334 read, 10 in I1; b: 0 in I1
- app-report: exit 0 27 s; a: 6382 read, 10 in I1; b: 0 in I1
- app-table: exit 0 27 s; a: 4905 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 6 s; a: 1167 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1817 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2500 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 891 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1057 read, 21 in I1; b: 0 in I1
- corpus: exit 0 102 s; a: 12136 read, 21 in I1; b: 0 in I1
- cprows: exit 0 23 s; a: 3919 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1502 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2356 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 635 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 784 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 784 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2136 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2464 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 9 s; a: 2414 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 8 s; a: 2485 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 628 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2349 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2411 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1827 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2316 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11975 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3404 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2345 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 2329 read, 13 in I1; b: 0 in I1
- odecore: exit 0 137 s; a: 23506 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 18 s; a: 2408 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 38 s; a: 8675 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 871 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 968 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …

## sagc: FAIL

- 1 unexpected; 61 s; logs `/p/projects/coen/julia-trait-bound/wt/w336b-exp/implementation/w336b/oracles-quick/sagc*`
- heads of this verdict: julia 269f81d4c9 TraitWorld 47e4f2b experiments 4ea5d14f
- 1 files against 0d77133d45: checked: 1 files; findings: 1 (exit 0)
- **Unexpected (1):**
  - `sagc gf.c: 1 findings`

