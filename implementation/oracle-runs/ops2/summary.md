# Oracles: ops2

Heads: julia 62d9fc68ef (wt/ops-julia2) TraitWorld 5e32228 experiments 3b8b3b18+dirty vanilla 45b6d15e34

Run: # oracles ops2 2026-12-24T06:32:12+01:00 csp14c18 job 4146979 load 56.37 72.05 78.89 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 5e32228 experiments 3b8b3b18+dirty vanilla 45b6d15e34 | corpus gates lib base suites mbuilds scan record sagc | 06:46:11 all done (839 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   94 known; rows: 319 of 413 pass; 94 expected failures of a deviation row (exit 0) (341 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 250 passed, 2 failed, 0 skipped (long) (319 s)
KNOWN(309)                   lib      1 known; files: 27 passed, 1 failed of 28 (105 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (273 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (428 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (161 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 13518 codes, 0 sites (0 disjoint, 0 wider), 90 tested, 34 optional (exit 0) (472 s)
KNOWN(299, 308, T-207, T-208, T-248) record   824 known; NOT READ (code of a package image: 34080 invokes); cases 34; (a) I1 below 340, I1 settled 419, code instances 2704326, dynamic calls 67083, invokes whose target's code is not kept 34080, named 65912, operation (compiler §2.7: no fault) 752, other direction: dynamic where the code dispatches nothing 11539, read 115114, records whose code is not kept 1505, targets whose code is not kept 4077, the oracle's own code (not read) 5579, with a record 117252; (b) reader 4: both 59266, checks 867, record 74063, record-only 14797, verifier 59331, verifier-only 65; record only by class: package: in a frame the build has 199, package: past a row the record leaves to dispatch (open issue 286) 14519, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72 (367 s)
PASS                         sagc     12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0) (229 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 94 known; 341 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/corpus*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- rows: 319 of 413 pass; 94 expected failures of a deviation row (exit 0)
- Known, 450 (1): `K42 XFAIL (450)`
- Known, 455 (1): `K40 XFAIL (455)`
- Known, 484 (5): `K43 XFAIL (484)`; `K44 XFAIL (484)`; `K45 XFAIL (484)` …
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-203 (1): `RS5 XFAIL (T-203)`
- Known, T-204 (1): `Q20 XFAIL (T-204)`
- Known, T-205 (2): `RV2 XFAIL (T-205)`; `RV2B XFAIL (T-205)`
- Known, T-206 (1): `RV6 XFAIL (T-206)`
- Known, T-208 (7): `E7A2 XFAIL (T-208)`; `E7A3 XFAIL (T-208)`; `E7A5 XFAIL (T-208)` …
- Known, T-215 (28): `K11 XFAIL (T-215)`; `K13 XFAIL (T-215)`; `K14 XFAIL (T-215)` …
- Known, T-246 (3): `M12 XFAIL (T-246)`; `M16 XFAIL (T-246)`; `M17 XFAIL (T-246)`
- Known, T-247 (39): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …

## gates: KNOWN(289, 670)

- 2 known; 319 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/gates*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- gates in force and stage gates: 250 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 105 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/lib*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- files: 27 passed, 1 failed of 28
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## base: KNOWN(304)

- 2 known; 273 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/base*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## suites: KNOWN(E-373)

- 2 known; 428 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/suites*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 161 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/mbuilds*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## scan: KNOWN(E-615)

- 2 known; 472 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/scan*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- corpus: phiscan: 13518 codes, 0 sites (0 disjoint, 0 wider), 90 tested, 34 optional (exit 0)
- table: phiscan: 5086 codes, 0 sites (0 disjoint, 0 wider), 29 tested, 25 optional (exit 0)
- report: phiscan: 9097 codes, 0 sites (0 disjoint, 0 wider), 35 tested, 26 optional (exit 0)
- plot: phiscan: 6252 codes, 0 sites (0 disjoint, 0 wider), 31 tested, 24 optional (exit 0)
- ode: phiscan: 11604 codes, 2 sites (0 disjoint, 2 wider), 65 tested, 26 optional (exit 0)
- lib: phiscan: 2893 codes, 0 sites (0 disjoint, 0 wider), 74 tested, 37 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`
- Exceptions that matched nothing (stale?): 301 `^scan (table|report): check \| disjoint \| MethodInstance for readtable\(::String, ::UInt8, ::Vector\{CSVColumn\}\) \| stmt [0-9]+ CSVCore\.jl:131 \|`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 824 known; 367 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/record*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- **Not read:** NOT READ (code of a package image: 34080 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 340, I1 settled 419, code instances 2704326, dynamic calls 67083, invokes whose target's code is not kept 34080, named 65912, operation (compiler §2.7: no fault) 752, other direction: dynamic where the code dispatches nothing 11539, read 115114, records whose code is not kept 1505, targets whose code is not kept 4077, the oracle's own code (not read) 5579, with a record 117252; (b) reader 4: both 59266, checks 867, record 74063, record-only 14797, verifier 59331, verifier-only 65; record only by class: package: in a frame the build has 199, package: past a row the record leaves to dispatch (open issue 286) 14519, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 17 s; a: 2510 read, 64 in I1; b: 0 in I1
- app-plot: exit 0 6 s; a: 1438 read, 10 in I1; b: 0 in I1
- app-report: exit 0 8 s; a: 1791 read, 10 in I1; b: 0 in I1
- app-table: exit 0 7 s; a: 1799 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1176 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 5 s; a: 1806 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 7 s; a: 1887 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 896 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1074 read, 21 in I1; b: 0 in I1
- corpus: exit 0 367 s; a: 30168 read, 103 in I1; b: 65 in I1
- cprows: exit 0 12 s; a: 3218 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1516 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 7 s; a: 1764 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 641 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 6 s; a: 1531 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 6 s; a: 1800 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 8 s; a: 1786 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 8 s; a: 1922 read, 33 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 611 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 7 s; a: 1756 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 7 s; a: 1783 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1805 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 8 s; a: 1736 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 56 s; a: 11742 read, 29 in I1; b: 0 in I1
- fc1-p7: exit 0 10 s; a: 2774 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 6 s; a: 1736 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 6 s; a: 1723 read, 13 in I1; b: 0 in I1
- odecore: exit 0 116 s; a: 19123 read, 71 in I1; b: 0 in I1
- sessionprogs: exit 0 7 s; a: 1788 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 24 s; a: 6373 read, 5 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 903 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 996 read, 30 in I1; b: 0 in I1
- Known, 299 (291): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (467): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (61): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at subarray.jl:162 in MethodInstance for Base.rm_singleton_indices(::Tuple{Vararg{Bool}}, ::StepRange{Int64, Int64}) pc 11: ` …

## sagc: PASS

- no failing item; 229 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops2/sagc*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 5e32228 experiments 3b8b3b18+dirty
- 12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0)

