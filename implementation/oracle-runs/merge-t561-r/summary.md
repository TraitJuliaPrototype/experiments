# Oracles: merge-t561-r

Heads: julia 5e7c0bb4a8 (wt/t561-julia) TraitWorld fb7d288 experiments 78ee15b8 vanilla 45b6d15e34

Run: e-t561-r 2026-12-23T22:33:50+01:00 csp14c11 job 4141231 load 13.30 11.93 24.71 | julia 5e7c0bb4a8 (wt/t561-julia) TraitWorld fb7d288 experiments 78ee15b8 vanilla 45b6d15e34 | scan | # oracles merge-t561-r 2026-12-23T22:33:50+01:00 csp14c11 job 4141232 load 13.30 11.93 24.71 | julia 5e7c0bb4a8 (wt/t561-julia) TraitWorld fb7d288 experiments 78ee15b8 vanilla 45b6d15e34 | corpus | 22:35:22 all done (92 s) | 22:35:42 all done (112 s) | 22:37:59 all done (251 s) | 22:38:22 all done (272 s) | 22:38:34 all done (284 s) | 22:40:24 all done (396 s) | 22:40:44 all done (414 s) | 22:42:59 all done (551 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   58 known; rows: 259 of 317 pass; 58 expected failures of a deviation row (exit 0) (112 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 240 passed, 1 failed, 0 skipped (long) (551 s)
KNOWN(309)                   lib      1 known; files: 27 passed, 1 failed of 28 (92 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (396 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (414 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (251 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 13222 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 34 optional (exit 0) (284 s)
KNOWN(299, 308, T-207, T-208, T-248) record   755 known; NOT READ (code of a package image: 42317 invokes); cases 34; (a) I1 below 318, I1 settled 386, code instances 2683347, dynamic calls 74729, invokes whose target's code is not kept 42317, named 73622, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 12866, read 183171, records whose code is not kept 24008, targets whose code is not kept 6401, the oracle's own code (not read) 5627, with a record 224761; (b) reader 4: both 1357, checks 717, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72 (272 s)
PASS                         sagc     11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0) (1 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 58 known; 112 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/corpus*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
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

- 1 known; 551 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/gates*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- gates in force and stage gates: 240 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 92 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/lib*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- files: 27 passed, 1 failed of 28
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 396 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/suites*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 414 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/mbuilds*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 251 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/base*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 284 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/scan*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- corpus: phiscan: 13222 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 34 optional (exit 0)
- table: phiscan: 4959 codes, 0 sites (0 disjoint, 0 wider), 18 tested, 23 optional (exit 0)
- report: phiscan: 8972 codes, 0 sites (0 disjoint, 0 wider), 24 tested, 24 optional (exit 0)
- plot: phiscan: 6183 codes, 0 sites (0 disjoint, 0 wider), 20 tested, 22 optional (exit 0)
- ode: phiscan: 10634 codes, 2 sites (0 disjoint, 2 wider), 54 tested, 23 optional (exit 0)
- lib: phiscan: 2876 codes, 0 sites (0 disjoint, 0 wider), 74 tested, 37 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`
- Exceptions that matched nothing (stale?): 301 `^scan (table|report): check \| disjoint \| MethodInstance for readtable\(::String, ::UInt8, ::Vector\{CSVColumn\}\) \| stmt [0-9]+ CSVCore\.jl:131 \|`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 755 known; 272 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/record*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- **Not read:** NOT READ (code of a package image: 42317 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 386, code instances 2683347, dynamic calls 74729, invokes whose target's code is not kept 42317, named 73622, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 12866, read 183171, records whose code is not kept 24008, targets whose code is not kept 6401, the oracle's own code (not read) 5627, with a record 224761; (b) reader 4: both 1357, checks 717, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 49 s; a: 10463 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 35 s; a: 8726 read, 10 in I1; b: 0 in I1
- app-report: exit 0 37 s; a: 9780 read, 10 in I1; b: 0 in I1
- app-table: exit 0 29 s; a: 5150 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 7 s; a: 3177 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 7 s; a: 3820 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 10 s; a: 4497 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 886 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1061 read, 21 in I1; b: 0 in I1
- corpus: exit 0 149 s; a: 19562 read, 22 in I1; b: 51 in I1
- cprows: exit 0 26 s; a: 5899 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1508 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 4354 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 639 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 774 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 774 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 9 s; a: 4137 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 4461 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 4415 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 10 s; a: 4478 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 5 s; a: 2638 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 9 s; a: 4342 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 10 s; a: 4412 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1815 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 11 s; a: 4319 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 55 s; a: 14006 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 5411 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 10 s; a: 4338 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 4324 read, 13 in I1; b: 0 in I1
- odecore: exit 0 130 s; a: 23753 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 21 s; a: 4413 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 37 s; a: 8965 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 892 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 982 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.#abstract_call_gf_by_type#159 pc 603: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#159 pc 259: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#159 pc 603: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (47): `b corpus package unresolved ! at operators.jl:320 in MethodInstance for !=(::Any, ::Nothing) pc 4: the frame is not in the record's reach | unresolved call`; `b corpus package unresolved convert at boot.jl:1175 in MethodInstance for Pair(::Symbol, ::Any) pc 21: the frame is not in the record's reach | unresolved call`; `b corpus package unresolved indexed_iterate at errorshow.jl:843 in MethodInstance for Base.var"#show_processed_backtrace#855"(::Bool, ::Nothing, ::typeof(Base.s` …

## sagc: PASS

- no failing item; 1 s; logs `/p/projects/coen/julia-trait-bound/wt/t561-exp/implementation/oracle-runs/merge-t561-r/sagc*`
- heads of this verdict: julia 5e7c0bb4a8 TraitWorld fb7d288 experiments 78ee15b8
- 11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0)

