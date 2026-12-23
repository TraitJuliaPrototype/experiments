# Oracles: s550

Heads: julia 09a15b530a (wt/s475r-julia2) TraitWorld fb7d288 experiments e1c7382b vanilla 45b6d15e34

Run:  | # oracles s550 2026-12-23T16:41:09+01:00 csp14c09 job 4138207 load 23.98 23.49 24.32 | julia 09a15b530a (wt/s475r-julia2) TraitWorld fb7d288 experiments e1c7382b vanilla 45b6d15e34 | lib | # oracles s550 2026-12-23T16:41:09+01:00 csp14c09 job 4138206 load 23.98 23.49 24.32 | julia 09a15b530a (wt/s475r-julia2) TraitWorld fb7d288 experiments e1c7382b vanilla 45b6d15e34 | scan | 16:41:12 all done (3 s) | 16:42:43 all done (94 s) | 16:43:04 all done (115 s) | 16:43:22 all done (133 s) | 16:45:25 all done (256 s) | 16:45:29 all done (260 s) | 16:45:50 all done (281 s) | 16:50:06 all done (537 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   58 known; rows: 259 of 317 pass; 58 expected failures of a deviation row (exit 0) (115 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 237 passed, 1 failed, 0 skipped (long) (537 s)
KNOWN(309)                   lib      1 known; files: 27 passed, 1 failed of 28 (94 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (133 s)
FAIL                         mbuilds  not finished;  (- s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (256 s)
KNOWN(301, E-615)            scan     4 known; corpus: phiscan: 13222 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 34 optional (exit 0) (280 s)
KNOWN(299, 308, T-207, T-208, T-248) record   755 known; NOT READ (code of a package image: 41896 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2675909, dynamic calls 74711, invokes whose target's code is not kept 41896, named 73604, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 12885, read 182748, records whose code is not kept 23840, targets whose code is not kept 6399, the oracle's own code (not read) 5566, with a record 224144; (b) reader 4: both 1357, checks 717, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72 (260 s)
PASS                         sagc     11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0) (3 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 58 known; 115 s; logs `implementation/oracle-runs/s550/corpus*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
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

- 1 known; 537 s; logs `implementation/oracle-runs/s550/gates*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
- gates in force and stage gates: 237 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 94 s; logs `implementation/oracle-runs/s550/lib*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
- files: 27 passed, 1 failed of 28
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 133 s; logs `implementation/oracle-runs/s550/suites*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: FAIL

- not finished; - s; logs `implementation/oracle-runs/s550/mbuilds*`
- heads of this verdict: (not recorded)

## base: KNOWN(304)

- 2 known; 256 s; logs `implementation/oracle-runs/s550/base*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(301, E-615)

- 4 known; 280 s; logs `implementation/oracle-runs/s550/scan*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
- corpus: phiscan: 13222 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 34 optional (exit 0)
- table: phiscan: 4959 codes, 1 sites (1 disjoint, 0 wider), 18 tested, 22 optional (exit 0)
- report: phiscan: 8972 codes, 1 sites (1 disjoint, 0 wider), 24 tested, 23 optional (exit 0)
- plot: phiscan: 6183 codes, 0 sites (0 disjoint, 0 wider), 20 tested, 22 optional (exit 0)
- ode: phiscan: 10634 codes, 2 sites (0 disjoint, 2 wider), 54 tested, 23 optional (exit 0)
- lib: phiscan: 2876 codes, 0 sites (0 disjoint, 0 wider), 74 tested, 37 optional (exit 0)
- Known, 301 (2): `scan table: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitCS`; `scan report: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitC`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 755 known; 260 s; logs `implementation/oracle-runs/s550/record*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
- **Not read:** NOT READ (code of a package image: 41896 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2675909, dynamic calls 74711, invokes whose target's code is not kept 41896, named 73604, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 12885, read 182748, records whose code is not kept 23840, targets whose code is not kept 6399, the oracle's own code (not read) 5566, with a record 224144; (b) reader 4: both 1357, checks 717, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 44 s; a: 10477 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 22 s; a: 8733 read, 10 in I1; b: 0 in I1
- app-report: exit 0 31 s; a: 9786 read, 10 in I1; b: 0 in I1
- app-table: exit 0 30 s; a: 5143 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 8 s; a: 3176 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 8 s; a: 3831 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 4511 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 894 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1070 read, 21 in I1; b: 0 in I1
- corpus: exit 0 151 s; a: 19532 read, 22 in I1; b: 51 in I1
- cprows: exit 0 27 s; a: 5929 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1512 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 4360 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 641 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 4129 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 10 s; a: 4453 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 11 s; a: 4411 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 11 s; a: 4490 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 6 s; a: 2618 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 10 s; a: 4352 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 10 s; a: 4408 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1830 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 11 s; a: 4328 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 58 s; a: 14027 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 5420 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 4343 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 10 s; a: 4325 read, 13 in I1; b: 0 in I1
- odecore: exit 0 105 s; a: 23522 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 22 s; a: 4394 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 24 s; a: 8670 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 893 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 988 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (47): `b corpus package unresolved == at operators.jl:320 in MethodInstance for !=(::Any, ::Nothing) pc 3: the frame is not in the record's reach | unresolved call`; `b corpus package unresolved indexed_iterate at errorshow.jl:843 in MethodInstance for Base.var"#show_processed_backtrace#855"(::Bool, ::Nothing, ::typeof(Base.s`; `b corpus package unresolved & at errorshow.jl:1146 in MethodInstance for Base._backtrace_collapse_repeated_locations!(::Vector{Any}) pc 171: the frame is not in` …

## sagc: PASS

- no failing item; 3 s; logs `implementation/oracle-runs/s550/sagc*`
- heads of this verdict: julia 09a15b530a TraitWorld fb7d288 experiments e1c7382b
- 11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0)

