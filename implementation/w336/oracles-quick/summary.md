# Oracles: oracles-quick

Heads: julia 8bd4cc0771 (wt/w336-julia) TraitWorld 47e4f2b experiments 23e7196f vanilla 45b6d15e34

Run: # oracles w336-quick 2026-12-20T15:27:36+01:00 csp14c01 job 4094840 load 48.49 48.81 33.63 | julia 8bd4cc0771 (wt/w336-julia) TraitWorld 47e4f2b experiments 23e7196f vanilla 45b6d15e34 | corpus gates record sagc | 15:33:27 all done (351 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (77 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 175 passed, 2 failed, 0 skipped (long) (351 s)
KNOWN(299, 308)              record   703 known; NOT READ (code of a package image: 33518 invokes); cases 34; (a) I1 below 317, I1 settled 386, code instances 2660172, dynamic calls 68503, invokes whose target's code is not kept 33518, named 67396, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9280, read 112818, records whose code is not kept 2683, targets whose code is not kept 4251, the oracle's own code (not read) 5588, with a record 117172; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (198 s)
PASS                         sagc     1 files against 0d77133d45: checked: 1 files; findings: 0 (exit 0) (58 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 77 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-quick/corpus*`
- heads of this verdict: julia 8bd4cc0771 TraitWorld 47e4f2b experiments 23e7196f
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: FAIL

- 1 unexpected; 351 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-quick/gates*`
- heads of this verdict: julia 8bd4cc0771 TraitWorld 47e4f2b experiments 23e7196f
- gates in force and stage gates: 175 passed, 2 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n138_member_composite_build.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308)

- 703 known; 198 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-quick/record*`
- heads of this verdict: julia 8bd4cc0771 TraitWorld 47e4f2b experiments 23e7196f
- **Not read:** NOT READ (code of a package image: 33518 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2660172, dynamic calls 68503, invokes whose target's code is not kept 33518, named 67396, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9280, read 112818, records whose code is not kept 2683, targets whose code is not kept 4251, the oracle's own code (not read) 5588, with a record 117172; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 20 s; a: 3917 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 8 s; a: 1973 read, 10 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2782 read, 10 in I1; b: 0 in I1
- app-table: exit 0 9 s; a: 2819 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1159 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1811 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2496 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 885 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1067 read, 21 in I1; b: 0 in I1
- corpus: exit 0 101 s; a: 12130 read, 21 in I1; b: 0 in I1
- cprows: exit 0 23 s; a: 3895 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1512 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2352 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 645 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 7 s; a: 2123 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 2445 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 9 s; a: 2405 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2478 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 613 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2335 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 8 s; a: 2402 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1840 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2320 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 56 s; a: 11952 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 3413 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2328 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2317 read, 13 in I1; b: 0 in I1
- odecore: exit 0 129 s; a: 21694 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 17 s; a: 2381 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 27 s; a: 6896 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 894 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 987 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …

## sagc: PASS

- no failing item; 58 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-quick/sagc*`
- heads of this verdict: julia 8bd4cc0771 TraitWorld 47e4f2b experiments 23e7196f
- 1 files against 0d77133d45: checked: 1 files; findings: 0 (exit 0)

