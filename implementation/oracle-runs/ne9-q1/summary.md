# Oracles: ne9-q1

Heads: julia 91711cfeda (wt/m384-julia) TraitWorld e2c8c38 experiments 0b5f42af vanilla 45b6d15e34

Run: # oracles ne9-q1 2026-12-23T00:49:24+01:00 csp14c23 job 4130848 load 45.80 31.87 25.33 | julia 91711cfeda (wt/m384-julia) TraitWorld e2c8c38 experiments 0b5f42af vanilla 45b6d15e34 | corpus gates record sagc | 00:58:11 all done (527 s)

```
FAIL                         corpus   14 unexpected; rows: 207 of 238 pass; 30 expected failures of a deviation row (exit 0) (109 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 182 passed, 1 failed, 0 skipped (long) (527 s)
KNOWN(299, 308, T-207, T-208) record   708 known; NOT READ (code of a package image: 36226 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2665539, dynamic calls 70917, invokes whose target's code is not kept 36226, named 69810, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10222, read 134028, records whose code is not kept 8104, targets whose code is not kept 4827, the oracle's own code (not read) 5543, with a record 146886; (b) reader 4: both 1322, checks 629, record 5810, record-only 4488, verifier 1326, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4388, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72 (260 s)
PASS                         sagc     1 files against 4d0484c6b0: checked: 1 files; findings: 0 (exit 0) (19 s)
```

## corpus: FAIL

- 14 unexpected; 109 s; logs `/p/projects/coen/julia-trait-bound/wt/ne9-exp/implementation/oracle-runs/ne9-q1/corpus*`
- heads of this verdict: julia 91711cfeda TraitWorld e2c8c38 experiments 0b5f42af
- rows: 207 of 238 pass; 30 expected failures of a deviation row (exit 0)
- **Unexpected (14):**
  - `K11 FAIL`
  - `K13 XFAIL (T-215)`
  - `K14 XFAIL (T-215)`
  - `K15 XFAIL (T-215)`
  - `K16 XFAIL (T-215)`
  - `K17 XFAIL (T-215)`
  - `K18 XFAIL (T-215)`
  - `K19 XFAIL (T-215)`
  - `K1 XFAIL (T-215)`
  - `K21 XFAIL (T-215)`
  - `K3 XFAIL (T-215)`
  - `K5 XFAIL (T-215)`
  - `K6 XFAIL (T-215)`
  - `K7 XFAIL (T-215)`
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

- 1 known; 527 s; logs `/p/projects/coen/julia-trait-bound/wt/ne9-exp/implementation/oracle-runs/ne9-q1/gates*`
- heads of this verdict: julia 91711cfeda TraitWorld e2c8c38 experiments 0b5f42af
- gates in force and stage gates: 182 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308, T-207, T-208)

- 708 known; 260 s; logs `/p/projects/coen/julia-trait-bound/wt/ne9-exp/implementation/oracle-runs/ne9-q1/record*`
- heads of this verdict: julia 91711cfeda TraitWorld e2c8c38 experiments 0b5f42af
- **Not read:** NOT READ (code of a package image: 36226 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2665539, dynamic calls 70917, invokes whose target's code is not kept 36226, named 69810, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10222, read 134028, records whose code is not kept 8104, targets whose code is not kept 4827, the oracle's own code (not read) 5543, with a record 146886; (b) reader 4: both 1322, checks 629, record 5810, record-only 4488, verifier 1326, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4388, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 46 s; a: 8880 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 20 s; a: 5325 read, 10 in I1; b: 0 in I1
- app-report: exit 0 25 s; a: 6371 read, 10 in I1; b: 0 in I1
- app-table: exit 0 27 s; a: 4903 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1162 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1807 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 2493 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 881 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1049 read, 21 in I1; b: 0 in I1
- corpus: exit 0 140 s; a: 15943 read, 22 in I1; b: 4 in I1
- cprows: exit 0 23 s; a: 3914 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1496 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2354 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 628 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 760 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 760 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2137 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 2455 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2410 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2474 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 630 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2341 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2407 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1829 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2309 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 59 s; a: 11965 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 3397 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 2336 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2319 read, 13 in I1; b: 0 in I1
- odecore: exit 0 137 s; a: 23386 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 18 s; a: 2405 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 39 s; a: 8672 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 6 s; a: 875 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 955 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`

## sagc: PASS

- no failing item; 19 s; logs `/p/projects/coen/julia-trait-bound/wt/ne9-exp/implementation/oracle-runs/ne9-q1/sagc*`
- heads of this verdict: julia 91711cfeda TraitWorld e2c8c38 experiments 0b5f42af
- 1 files against 4d0484c6b0: checked: 1 files; findings: 0 (exit 0)

