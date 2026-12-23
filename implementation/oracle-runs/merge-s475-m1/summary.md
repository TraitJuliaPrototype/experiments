# Oracles: merge-s475-m1

Heads: julia 09a15b530a (wt/s475r-julia2) TraitWorld 014af5b experiments 2d54b9ad vanilla 45b6d15e34

Run: s475-m1 2026-12-23T13:54:20+01:00 csp14c09 job 4137431 load 9.29 3.20 2.65 | julia 09a15b530a (wt/s475r-julia2) TraitWorld 014af5b experiments 2d54b9ad vanilla 45b6d15e34 | corpus | # oracles merge-s475-m1 2026-12-23T13:54:20+01:00 csp14c09 job 4137430 load 9.29 3.20 2.65 | julia 09a15b530a (wt/s475r-julia2) TraitWorld 014af5b experiments 2d54b9ad vanilla 45b6d15e34 | suites | 13:55:42 all done (84 s) | 13:56:12 all done (112 s) | 13:57:57 all done (220 s) | 13:58:32 all done (252 s) | 13:58:47 all done (267 s) | 13:59:11 all done (291 s) | 14:01:06 all done (406 s) | 14:02:43 all done (506 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   58 known; rows: 259 of 317 pass; 58 expected failures of a deviation row (exit 0) (112 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 234 passed, 1 failed, 0 skipped (long) (506 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (84 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (406 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (252 s)
KNOWN(301, E-615)            scan     4 known; corpus: phiscan: 13179 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 32 optional (exit 0) (291 s)
KNOWN(299, 308, T-207, T-208, T-248) record   755 known; NOT READ (code of a package image: 41387 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2667592, dynamic calls 74510, invokes whose target's code is not kept 41387, named 73403, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 12740, read 177190, records whose code is not kept 21910, targets whose code is not kept 6170, the oracle's own code (not read) 5607, with a record 215786; (b) reader 4: both 1357, checks 717, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72 (267 s)
PASS                         sagc     11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0) (220 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 58 known; 112 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/corpus*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- rows: 259 of 317 pass; 58 expected failures of a deviation row (exit 0)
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
- Known, T-247 (3): `M40 XFAIL (T-247)`; `M41 XFAIL (T-247)`; `M42 XFAIL (T-247)`

## gates: KNOWN(289)

- 1 known; 506 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/gates*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- gates in force and stage gates: 234 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 84 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/lib*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 406 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/suites*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## base: KNOWN(304)

- 2 known; 252 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/base*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(301, E-615)

- 4 known; 291 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/scan*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- corpus: phiscan: 13179 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 32 optional (exit 0)
- table: phiscan: 4914 codes, 1 sites (1 disjoint, 0 wider), 15 tested, 20 optional (exit 0)
- report: phiscan: 8927 codes, 1 sites (1 disjoint, 0 wider), 21 tested, 21 optional (exit 0)
- plot: phiscan: 6138 codes, 0 sites (0 disjoint, 0 wider), 17 tested, 20 optional (exit 0)
- ode: phiscan: 10589 codes, 2 sites (0 disjoint, 2 wider), 51 tested, 21 optional (exit 0)
- lib: phiscan: 2780 codes, 0 sites (0 disjoint, 0 wider), 74 tested, 35 optional (exit 0)
- Known, 301 (2): `scan table: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitCS`; `scan report: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitC`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 755 known; 267 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/record*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- **Not read:** NOT READ (code of a package image: 41387 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2667592, dynamic calls 74510, invokes whose target's code is not kept 41387, named 73403, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 12740, read 177190, records whose code is not kept 21910, targets whose code is not kept 6170, the oracle's own code (not read) 5607, with a record 215786; (b) reader 4: both 1357, checks 717, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 49 s; a: 10234 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 34 s; a: 8478 read, 10 in I1; b: 0 in I1
- app-report: exit 0 39 s; a: 9531 read, 10 in I1; b: 0 in I1
- app-table: exit 0 26 s; a: 4901 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 6 s; a: 2930 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 7 s; a: 3585 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 4265 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 894 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1070 read, 21 in I1; b: 0 in I1
- corpus: exit 0 149 s; a: 19329 read, 22 in I1; b: 51 in I1
- cprows: exit 0 26 s; a: 5647 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1512 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 4114 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 641 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 9 s; a: 3883 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 4207 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 4165 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 10 s; a: 4244 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 5 s; a: 2372 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 9 s; a: 4106 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 4162 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1830 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 11 s; a: 4082 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 54 s; a: 13788 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 5174 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 4097 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 4079 read, 13 in I1; b: 0 in I1
- odecore: exit 0 128 s; a: 23565 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 20 s; a: 4148 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 37 s; a: 8724 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 893 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 988 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (47): `b corpus package unresolved == at operators.jl:320 in MethodInstance for !=(::Any, ::Nothing) pc 3: the frame is not in the record's reach | unresolved call`; `b corpus package unresolved indexed_iterate at errorshow.jl:843 in MethodInstance for Base.var"#show_processed_backtrace#855"(::Bool, ::Nothing, ::typeof(Base.s`; `b corpus package unresolved & at errorshow.jl:1146 in MethodInstance for Base._backtrace_collapse_repeated_locations!(::Vector{Any}) pc 171: the frame is not in` …

## sagc: PASS

- no failing item; 220 s; logs `/p/projects/coen/julia-trait-bound/wt/s475r-exp/implementation/oracle-runs/merge-s475-m1/sagc*`
- heads of this verdict: julia 09a15b530a TraitWorld 014af5b experiments 2d54b9ad
- 11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0)

