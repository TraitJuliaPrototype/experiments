# Oracles: oracles-quick

Heads: julia a842dc7181 (wt/w352b-julia) TraitWorld fcf25c3 experiments 5ef83595 vanilla 45b6d15e34

Run: # oracles w352b-quick 2026-12-22T21:43:31+01:00 csp14c07 job 4128297 load 69.55 67.58 69.68 | julia a842dc7181 (wt/w352b-julia) TraitWorld fcf25c3 experiments 5ef83595 vanilla 45b6d15e34 | corpus gates record sagc | 21:52:30 all done (539 s)

```
KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206) corpus   10 known; rows: 180 of 190 pass; 10 expected failures of a deviation row (exit 0) (100 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 186 passed, 1 failed, 0 skipped (long) (539 s)
KNOWN(299, 308, T-207)       record   707 known; NOT READ (code of a package image: 36012 invokes); cases 34; (a) I1 below 317, I1 settled 386, code instances 2665883, dynamic calls 70666, invokes whose target's code is not kept 36012, named 69559, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10140, read 133440, records whose code is not kept 8105, targets whose code is not kept 4824, the oracle's own code (not read) 5625, with a record 146298; (b) reader 4: both 1288, checks 580, record 5766, record-only 4478, verifier 1292, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4379, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (264 s)
PASS                         sagc     2 files against 4d0484c6b0: checked: 2 files; findings: 0 (exit 0) (68 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206)

- 10 known; 100 s; logs `/p/projects/coen/julia-trait-bound/wt/w352b-exp/implementation/w352b/oracles-quick/corpus*`
- heads of this verdict: julia a842dc7181 TraitWorld fcf25c3 experiments 5ef83595
- rows: 180 of 190 pass; 10 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-203 (1): `RS5 XFAIL (T-203)`
- Known, T-204 (1): `Q20 XFAIL (T-204)`
- Known, T-205 (2): `RV2 XFAIL (T-205)`; `RV2B XFAIL (T-205)`
- Known, T-206 (1): `RV6 XFAIL (T-206)`

## gates: KNOWN(289)

- 1 known; 539 s; logs `/p/projects/coen/julia-trait-bound/wt/w352b-exp/implementation/w352b/oracles-quick/gates*`
- heads of this verdict: julia a842dc7181 TraitWorld fcf25c3 experiments 5ef83595
- gates in force and stage gates: 186 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308, T-207)

- 707 known; 264 s; logs `/p/projects/coen/julia-trait-bound/wt/w352b-exp/implementation/w352b/oracles-quick/record*`
- heads of this verdict: julia a842dc7181 TraitWorld fcf25c3 experiments 5ef83595
- **Not read:** NOT READ (code of a package image: 36012 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2665883, dynamic calls 70666, invokes whose target's code is not kept 36012, named 69559, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10140, read 133440, records whose code is not kept 8105, targets whose code is not kept 4824, the oracle's own code (not read) 5625, with a record 146298; (b) reader 4: both 1288, checks 580, record 5766, record-only 4478, verifier 1292, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4379, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 49 s; a: 8879 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 21 s; a: 5310 read, 10 in I1; b: 0 in I1
- app-report: exit 0 28 s; a: 6354 read, 10 in I1; b: 0 in I1
- app-table: exit 0 28 s; a: 4894 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1164 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1808 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 2490 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 897 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1067 read, 21 in I1; b: 0 in I1
- corpus: exit 0 131 s; a: 15228 read, 21 in I1; b: 4 in I1
- cprows: exit 0 23 s; a: 3903 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1511 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2342 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 647 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 779 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 779 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2124 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 2446 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2404 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 10 s; a: 2467 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 628 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2337 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2401 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 7 s; a: 1825 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2316 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 59 s; a: 11961 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3404 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 2334 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2313 read, 13 in I1; b: 0 in I1
- odecore: exit 0 145 s; a: 23513 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 17 s; a: 2393 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 40 s; a: 8662 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 885 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 975 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 259: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …

## sagc: PASS

- no failing item; 68 s; logs `/p/projects/coen/julia-trait-bound/wt/w352b-exp/implementation/w352b/oracles-quick/sagc*`
- heads of this verdict: julia a842dc7181 TraitWorld fcf25c3 experiments 5ef83595
- 2 files against 4d0484c6b0: checked: 2 files; findings: 0 (exit 0)

