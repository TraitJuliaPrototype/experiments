# Oracles: ne7-quick

Heads: julia d6bdd51ceb (wt/ne5r-julia) TraitWorld fcf25c3 experiments 570198c8 vanilla 45b6d15e34

Run: # oracles ne7-quick 2026-12-20T20:17:45+01:00 csp14c01 job 4095951 load 61.95 61.57 60.48 | julia d6bdd51ceb (wt/ne5r-julia) TraitWorld fcf25c3 experiments 24f90a86 vanilla 45b6d15e34 | corpus gates record sagc | 20:26:05 all done (500 s) | # oracles ne7-quick 2026-12-20T20:26:41+01:00 csp14c01 job 4095968 load 66.60 65.22 63.26 | julia d6bdd51ceb (wt/ne5r-julia) TraitWorld fcf25c3 experiments 570198c8 vanilla 45b6d15e34 | corpus gates record sagc | 20:34:57 all done (496 s)

```
KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208) corpus   17 known; rows: 189 of 206 pass; 17 expected failures of a deviation row (exit 0) (99 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 173 passed, 1 failed, 0 skipped (long) (496 s)
KNOWN(299, 308, T-207, T-208) record   708 known; NOT READ (code of a package image: 36842 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2665096, dynamic calls 70545, invokes whose target's code is not kept 36842, named 69438, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10245, read 140920, records whose code is not kept 9250, targets whose code is not kept 4924, the oracle's own code (not read) 5555, with a record 160214; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (213 s)
PASS                         sagc     skipped: no src/*.c differs from d6bdd51ceb (0 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208)

- 17 known; 99 s; logs `/p/projects/coen/julia-trait-bound/wt/ne7-exp/implementation/oracle-runs/ne7-quick/corpus*`
- heads of this verdict: julia d6bdd51ceb TraitWorld fcf25c3 experiments 570198c8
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

- 1 known; 496 s; logs `/p/projects/coen/julia-trait-bound/wt/ne7-exp/implementation/oracle-runs/ne7-quick/gates*`
- heads of this verdict: julia d6bdd51ceb TraitWorld fcf25c3 experiments 570198c8
- gates in force and stage gates: 173 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308, T-207, T-208)

- 708 known; 213 s; logs `/p/projects/coen/julia-trait-bound/wt/ne7-exp/implementation/oracle-runs/ne7-quick/record*`
- heads of this verdict: julia d6bdd51ceb TraitWorld fcf25c3 experiments 570198c8
- **Not read:** NOT READ (code of a package image: 36842 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2665096, dynamic calls 70545, invokes whose target's code is not kept 36842, named 69438, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10245, read 140920, records whose code is not kept 9250, targets whose code is not kept 4924, the oracle's own code (not read) 5555, with a record 160214; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 28 s; a: 10151 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 13 s; a: 8418 read, 10 in I1; b: 0 in I1
- app-report: exit 0 16 s; a: 9506 read, 10 in I1; b: 0 in I1
- app-table: exit 0 13 s; a: 4824 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1162 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 7 s; a: 1804 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 2485 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 886 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 7 s; a: 1057 read, 21 in I1; b: 0 in I1
- corpus: exit 0 129 s; a: 15664 read, 22 in I1; b: 4 in I1
- cprows: exit 0 15 s; a: 3876 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1499 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2338 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 630 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 773 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 773 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 9 s; a: 2112 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 2439 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2388 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2466 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 610 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 9 s; a: 2329 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2385 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1826 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 10 s; a: 2307 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 59 s; a: 11941 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3397 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 2325 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 2309 read, 13 in I1; b: 0 in I1
- odecore: exit 0 119 s; a: 23437 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 9 s; a: 2367 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 25 s; a: 8605 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 875 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 956 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`

## sagc: PASS

- no failing item; 0 s; logs `/p/projects/coen/julia-trait-bound/wt/ne7-exp/implementation/oracle-runs/ne7-quick/sagc*`
- heads of this verdict: julia d6bdd51ceb TraitWorld fcf25c3 experiments 570198c8
- skipped: no src/*.c differs from d6bdd51ceb

