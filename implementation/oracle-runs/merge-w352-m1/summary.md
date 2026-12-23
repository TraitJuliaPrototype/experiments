# Oracles: merge-w352-m1

Heads: julia 89d9f2c4a3 (wt/w352c-julia) TraitWorld f09d0c3 experiments 47cf8db7 vanilla 45b6d15e34

Run: uites mbuilds lib | 00:51:06 all done (460 s) | 00:52:02 all done (516 s) | 00:56:59 all done (813 s) | # oracles merge-w352-m1 2026-12-23T00:57:09+01:00 login02 job local load 15.13 13.68 13.15 | julia 89d9f2c4a3 (wt/w352c-julia) TraitWorld f09d0c3 experiments 6febe6b5 vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan record sagc | 00:57:09 all done (0 s) | # oracles merge-w352-m1 2026-12-23T00:57:53+01:00 csp14c08 job 4130880 load 70.04 71.75 72.56 | julia 89d9f2c4a3 (wt/w352c-julia) TraitWorld f09d0c3 experiments 47cf8db7 vanilla 45b6d15e34 | mbuilds | 01:04:41 all done (408 s)

```
KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208) corpus   17 known; rows: 189 of 206 pass; 17 expected failures of a deviation row (exit 0) (92 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
KNOWN(289)                   gates    1 known; gates in force and stage gates: 193 passed, 1 failed, 0 skipped (long) (516 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (89 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (407 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (408 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (254 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
KNOWN(301, E-615)            scan     4 known; corpus: phiscan: 8468 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 32 optional (exit 0) (273 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
KNOWN(299, 308, T-207, T-208) record   708 known; NOT READ (code of a package image: 32379 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2662759, dynamic calls 69824, invokes whose target's code is not kept 32379, named 68717, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9440, read 113340, records whose code is not kept 1558, targets whose code is not kept 4117, the oracle's own code (not read) 5582, with a record 115984; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (187 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
PASS                         sagc     4 files against 4d0484c6b0: checked: 4 files; findings: 0 (exit 0) (105 s) [heads: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5]
```

## corpus: KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208)

- 17 known; 92 s; logs `implementation/oracle-runs/merge-w352-m1/corpus*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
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

- 1 known; 516 s; logs `implementation/oracle-runs/merge-w352-m1/gates*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
- gates in force and stage gates: 193 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 89 s; logs `implementation/oracle-runs/merge-w352-m1/lib*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 407 s; logs `implementation/oracle-runs/merge-w352-m1/suites*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 408 s; logs `implementation/oracle-runs/merge-w352-m1/mbuilds*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 254 s; logs `implementation/oracle-runs/merge-w352-m1/base*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(301, E-615)

- 4 known; 273 s; logs `implementation/oracle-runs/merge-w352-m1/scan*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
- corpus: phiscan: 8468 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 32 optional (exit 0)
- table: phiscan: 4908 codes, 1 sites (1 disjoint, 0 wider), 15 tested, 20 optional (exit 0)
- report: phiscan: 8920 codes, 1 sites (1 disjoint, 0 wider), 21 tested, 21 optional (exit 0)
- plot: phiscan: 6131 codes, 0 sites (0 disjoint, 0 wider), 17 tested, 20 optional (exit 0)
- ode: phiscan: 11477 codes, 2 sites (0 disjoint, 2 wider), 51 tested, 22 optional (exit 0)
- lib: phiscan: 2756 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 35 optional (exit 0)
- Known, 301 (2): `scan table: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitCS`; `scan report: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitC`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208)

- 708 known; 187 s; logs `implementation/oracle-runs/merge-w352-m1/record*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
- **Not read:** NOT READ (code of a package image: 32379 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2662759, dynamic calls 69824, invokes whose target's code is not kept 32379, named 68717, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9440, read 113340, records whose code is not kept 1558, targets whose code is not kept 4117, the oracle's own code (not read) 5582, with a record 115984; (b) reader 4: both 1303, checks 595, record 5788, record-only 4485, verifier 1307, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4386, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 20 s; a: 3106 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 8 s; a: 1965 read, 10 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2316 read, 10 in I1; b: 0 in I1
- app-table: exit 0 8 s; a: 2363 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 4 s; a: 1164 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1817 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 8 s; a: 2493 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 884 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1058 read, 21 in I1; b: 0 in I1
- corpus: exit 0 115 s; a: 15673 read, 22 in I1; b: 4 in I1
- cprows: exit 0 14 s; a: 3901 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1502 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2351 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 645 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 778 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 778 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 7 s; a: 2135 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2456 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 9 s; a: 2410 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2475 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 627 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2339 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2407 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 5 s; a: 1835 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2311 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 54 s; a: 11959 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 3403 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2333 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2320 read, 13 in I1; b: 0 in I1
- odecore: exit 0 119 s; a: 20878 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 9 s; a: 2389 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 21 s; a: 6404 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 887 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 978 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 259: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`

## sagc: PASS

- no failing item; 105 s; logs `implementation/oracle-runs/merge-w352-m1/sagc*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 6febe6b5 (**differ from the run's: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments 47cf8db7**)
- 4 files against 4d0484c6b0: checked: 4 files; findings: 0 (exit 0)

