# Oracles: oracles-quick

Heads: julia 122b26808c (wt/m424-julia) TraitWorld fcf25c3 experiments 564a8284 vanilla 45b6d15e34

Run: # oracles m424-quick 2026-12-23T00:04:17+01:00 csp14c04 job 4130639 load 43.26 49.30 48.63 | julia 122b26808c (wt/m424-julia) TraitWorld fcf25c3 experiments 564a8284 vanilla 45b6d15e34 | corpus gates record sagc | 00:13:06 all done (529 s)

```
KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208) corpus   17 known; rows: 189 of 206 pass; 17 expected failures of a deviation row (exit 0) (104 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 183 passed, 1 failed, 0 skipped (long) (529 s)
KNOWN(299, 308, T-207, T-208) record   708 known; NOT READ (code of a package image: 35286 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2665805, dynamic calls 70261, invokes whose target's code is not kept 35286, named 69154, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9558, read 121208, records whose code is not kept 3622, targets whose code is not kept 4467, the oracle's own code (not read) 5621, with a record 127511; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (244 s)
PASS                         sagc     4 files against 4d0484c6b0: checked: 4 files; findings: 0 (exit 0) (104 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208)

- 17 known; 104 s; logs `/p/projects/coen/julia-trait-bound/wt/m424-exp/implementation/m424/oracles-quick/corpus*`
- heads of this verdict: julia 122b26808c TraitWorld fcf25c3 experiments 564a8284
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

- 1 known; 529 s; logs `/p/projects/coen/julia-trait-bound/wt/m424-exp/implementation/m424/oracles-quick/gates*`
- heads of this verdict: julia 122b26808c TraitWorld fcf25c3 experiments 564a8284
- gates in force and stage gates: 183 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308, T-207, T-208)

- 708 known; 244 s; logs `/p/projects/coen/julia-trait-bound/wt/m424-exp/implementation/m424/oracles-quick/record*`
- heads of this verdict: julia 122b26808c TraitWorld fcf25c3 experiments 564a8284
- **Not read:** NOT READ (code of a package image: 35286 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2665805, dynamic calls 70261, invokes whose target's code is not kept 35286, named 69154, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9558, read 121208, records whose code is not kept 3622, targets whose code is not kept 4467, the oracle's own code (not read) 5621, with a record 127511; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 53 s; a: 8466 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 9 s; a: 1988 read, 10 in I1; b: 0 in I1
- app-report: exit 0 12 s; a: 2798 read, 10 in I1; b: 0 in I1
- app-table: exit 0 10 s; a: 2829 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1166 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1821 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2499 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 894 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1061 read, 21 in I1; b: 0 in I1
- corpus: exit 0 132 s; a: 15685 read, 22 in I1; b: 4 in I1
- cprows: exit 0 25 s; a: 3922 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1505 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 8 s; a: 2362 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 651 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 786 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 786 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 7 s; a: 2144 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 2466 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 9 s; a: 2418 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2482 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 632 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2349 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2415 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1837 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2317 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11959 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 3407 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2342 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2329 read, 13 in I1; b: 0 in I1
- odecore: exit 0 134 s; a: 21697 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 18 s; a: 2408 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 27 s; a: 6916 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 892 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 979 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 259: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`

## sagc: PASS

- no failing item; 104 s; logs `/p/projects/coen/julia-trait-bound/wt/m424-exp/implementation/m424/oracles-quick/sagc*`
- heads of this verdict: julia 122b26808c TraitWorld fcf25c3 experiments 564a8284
- 4 files against 4d0484c6b0: checked: 4 files; findings: 0 (exit 0)

