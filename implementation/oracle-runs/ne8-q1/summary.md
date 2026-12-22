# Oracles: ne8-q1

Heads: julia d6bdd51ceb (wt/ne5r-julia) TraitWorld 992071b experiments a0ca2210 vanilla 45b6d15e34

Run: # oracles ne8-q1 2026-12-22T19:43:31+01:00 csp14c04 job 4127993 load 59.13 58.27 58.95 | julia d6bdd51ceb (wt/ne5r-julia) TraitWorld 992071b experiments a0ca2210 vanilla 45b6d15e34 | corpus gates record sagc | 19:57:29 all done (838 s)

```
KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208) corpus   17 known; rows: 189 of 206 pass; 17 expected failures of a deviation row (exit 0) (142 s)
FAIL                         gates    6 unexpected; gates in force and stage gates: 173 passed, 7 failed, 0 skipped (long) (838 s)
KNOWN(299, 308, T-207, T-208) record   708 known; NOT READ (code of a package image: 37320 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2665408, dynamic calls 70600, invokes whose target's code is not kept 37320, named 69493, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10290, read 141216, records whose code is not kept 9249, targets whose code is not kept 4965, the oracle's own code (not read) 5573, with a record 160508; (b) reader 4: both 1303, checks 596, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (336 s)
PASS                         sagc     skipped: no src/*.c differs from d6bdd51ceb (0 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208)

- 17 known; 142 s; logs `/p/projects/coen/julia-trait-bound/wt/ne8-exp/implementation/oracle-runs/ne8-q1/corpus*`
- heads of this verdict: julia d6bdd51ceb TraitWorld 992071b experiments a0ca2210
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

## gates: FAIL

- 6 unexpected; 838 s; logs `/p/projects/coen/julia-trait-bound/wt/ne8-exp/implementation/oracle-runs/ne8-q1/gates*`
- heads of this verdict: julia d6bdd51ceb TraitWorld 992071b experiments a0ca2210
- gates in force and stage gates: 173 passed, 7 failed, 0 skipped (long)
- **Unexpected (6):**
  - `FAIL n136_member_composite_session.jl (exit 1)`
  - `FAIL n137_member_wide_entry_session.jl (exit 1)`
  - `FAIL n138_member_composite_build.jl (exit 1)`
  - `FAIL n139_member_cache_invariant_session.jl (exit 1)`
  - `FAIL n140_member_union_session.jl (exit 1)`
  - `FAIL n141_member_union_build.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308, T-207, T-208)

- 708 known; 336 s; logs `/p/projects/coen/julia-trait-bound/wt/ne8-exp/implementation/oracle-runs/ne8-q1/record*`
- heads of this verdict: julia d6bdd51ceb TraitWorld 992071b experiments a0ca2210
- **Not read:** NOT READ (code of a package image: 37320 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2665408, dynamic calls 70600, invokes whose target's code is not kept 37320, named 69493, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10290, read 141216, records whose code is not kept 9249, targets whose code is not kept 4965, the oracle's own code (not read) 5573, with a record 160508; (b) reader 4: both 1303, checks 596, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 63 s; a: 10198 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 44 s; a: 8469 read, 10 in I1; b: 0 in I1
- app-report: exit 0 49 s; a: 9517 read, 10 in I1; b: 0 in I1
- app-table: exit 0 30 s; a: 4875 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 7 s; a: 1162 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 7 s; a: 1804 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2485 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 886 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1057 read, 21 in I1; b: 0 in I1
- corpus: exit 0 194 s; a: 15670 read, 22 in I1; b: 4 in I1
- cprows: exit 0 45 s; a: 3893 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1499 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 2338 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 630 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 773 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 773 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2112 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 10 s; a: 2439 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 13 s; a: 2388 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 10 s; a: 2466 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 610 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2329 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2385 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 7 s; a: 1826 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 11 s; a: 2307 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 70 s; a: 11947 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 14 s; a: 3397 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 2325 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 10 s; a: 2309 read, 13 in I1; b: 0 in I1
- odecore: exit 0 161 s; a: 23476 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 40 s; a: 2384 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 45 s; a: 8656 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 6 s; a: 875 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 956 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`

## sagc: PASS

- no failing item; 0 s; logs `/p/projects/coen/julia-trait-bound/wt/ne8-exp/implementation/oracle-runs/ne8-q1/sagc*`
- heads of this verdict: julia d6bdd51ceb TraitWorld 992071b experiments a0ca2210
- skipped: no src/*.c differs from d6bdd51ceb

