# Oracles: merge-ne7-q1

Heads: julia 4d0484c6b0 (julia-next) TraitWorld fcf25c3 experiments f8778fab vanilla 45b6d15e34

Run: # oracles merge-ne7-q1 2026-12-20T20:46:33+01:00 csp14c02 job 4096036 load 5.87 4.00 4.24 | julia 4d0484c6b0 (julia-next) TraitWorld fcf25c3 experiments f8778fab vanilla 45b6d15e34 | corpus gates record sagc | 20:55:12 all done (519 s)

```
KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208) corpus   17 known; rows: 189 of 206 pass; 17 expected failures of a deviation row (exit 0) (91 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 179 passed, 1 failed, 0 skipped (long) (519 s)
KNOWN(299, 308, T-207, T-208) record   708 known; NOT READ (code of a package image: 33397 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2663501, dynamic calls 70121, invokes whose target's code is not kept 33397, named 69014, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9420, read 112439, records whose code is not kept 1274, targets whose code is not kept 4176, the oracle's own code (not read) 5613, with a record 114269; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (192 s)
PASS                         sagc     skipped: no src/*.c differs from 4d0484c6b0 (0 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208)

- 17 known; 91 s; logs `/p/projects/coen/julia-trait-bound/experiments/implementation/oracle-runs/merge-ne7-q1/corpus*`
- heads of this verdict: julia 4d0484c6b0 TraitWorld fcf25c3 experiments f8778fab
- rows: 189 of 206 pass; 17 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-203 (1): `RS5 XFAIL (T-203)`
- Known, T-204 (1): `Q20 XFAIL (T-204)`
- Known, T-205 (2): `RV2 XFAIL (T-205)`; `RV2B XFAIL (T-205)`
- Known, T-206 (1): `RV6 XFAIL (T-206)`
- Known, T-208 (7): `E7A2 XFAIL (T-208)`; `E7A3 XFAIL (T-208)`; `E7A5 XFAIL (T-208)` …

## gates: KNOWN(289)

- 1 known; 519 s; logs `/p/projects/coen/julia-trait-bound/experiments/implementation/oracle-runs/merge-ne7-q1/gates*`
- heads of this verdict: julia 4d0484c6b0 TraitWorld fcf25c3 experiments f8778fab
- gates in force and stage gates: 179 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308, T-207, T-208)

- 708 known; 192 s; logs `/p/projects/coen/julia-trait-bound/experiments/implementation/oracle-runs/merge-ne7-q1/record*`
- heads of this verdict: julia 4d0484c6b0 TraitWorld fcf25c3 experiments f8778fab
- **Not read:** NOT READ (code of a package image: 33397 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2663501, dynamic calls 70121, invokes whose target's code is not kept 33397, named 69014, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9420, read 112439, records whose code is not kept 1274, targets whose code is not kept 4176, the oracle's own code (not read) 5613, with a record 114269; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 21 s; a: 3118 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 9 s; a: 1979 read, 10 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2332 read, 10 in I1; b: 0 in I1
- app-table: exit 0 9 s; a: 2379 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1169 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1827 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 2508 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 895 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1075 read, 21 in I1; b: 0 in I1
- corpus: exit 0 122 s; a: 15683 read, 22 in I1; b: 4 in I1
- cprows: exit 0 15 s; a: 3918 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1520 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2373 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 654 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 784 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 784 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 7 s; a: 2152 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2470 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 9 s; a: 2427 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2491 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 638 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2356 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2424 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1838 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2339 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11976 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3424 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 2348 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2335 read, 13 in I1; b: 0 in I1
- odecore: exit 0 112 s; a: 19484 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 9 s; a: 2409 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 23 s; a: 6422 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 909 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 999 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`

## sagc: PASS

- no failing item; 0 s; logs `/p/projects/coen/julia-trait-bound/experiments/implementation/oracle-runs/merge-ne7-q1/sagc*`
- heads of this verdict: julia 4d0484c6b0 TraitWorld fcf25c3 experiments f8778fab
- skipped: no src/*.c differs from 4d0484c6b0

