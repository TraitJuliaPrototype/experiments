# Oracles: full-next

Heads: julia d5d6167518 (julia-next) TraitWorld 47e4f2b experiments fe741ff5 vanilla 45b6d15e34

Run: # oracles full-next 2026-12-20T12:07:03+01:00 csp14c01 job 4093605 load 7.25 7.94 9.34 | julia d5d6167518 (julia-next) TraitWorld 47e4f2b experiments fe741ff5 vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan record sagc | 12:17:44 all done (641 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (103 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 165 passed, 1 failed, 0 skipped (long) (287 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (79 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (302 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (339 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (263 s)
KNOWN(301, E-615)            scan     4 known; corpus: phiscan: 3793 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 32 optional (exit 0) (217 s)
KNOWN(299, 308)              record   703 known; NOT READ (code of a package image: 31978 invokes); cases 34; (a) I1 below 317, I1 settled 386, code instances 2660913, dynamic calls 68137, invokes whose target's code is not kept 31978, named 67041, operation (compiler §2.7: no fault) 710, other direction: dynamic where the code dispatches nothing 9186, read 108020, records whose code is not kept 1272, targets whose code is not kept 4031, the oracle's own code (not read) 5608, with a record 109842; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (174 s)
PASS                         sagc     skipped: no src/*.c differs from d5d6167518 (0 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 103 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/corpus*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: KNOWN(289)

- 1 known; 287 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/gates*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- gates in force and stage gates: 165 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 79 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/lib*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 302 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/suites*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 339 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/mbuilds*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 263 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/base*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(301, E-615)

- 4 known; 217 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/scan*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- corpus: phiscan: 3793 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 32 optional (exit 0)
- table: phiscan: 4908 codes, 1 sites (1 disjoint, 0 wider), 15 tested, 20 optional (exit 0)
- report: phiscan: 8920 codes, 1 sites (1 disjoint, 0 wider), 21 tested, 21 optional (exit 0)
- plot: phiscan: 6131 codes, 0 sites (0 disjoint, 0 wider), 17 tested, 20 optional (exit 0)
- ode: phiscan: 10458 codes, 2 sites (0 disjoint, 2 wider), 51 tested, 21 optional (exit 0)
- lib: phiscan: 2756 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 35 optional (exit 0)
- Known, 301 (2): `scan table: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitCS`; `scan report: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitC`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308)

- 703 known; 174 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/record*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- **Not read:** NOT READ (code of a package image: 31978 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2660913, dynamic calls 68137, invokes whose target's code is not kept 31978, named 67041, operation (compiler §2.7: no fault) 710, other direction: dynamic where the code dispatches nothing 9186, read 108020, records whose code is not kept 1272, targets whose code is not kept 4031, the oracle's own code (not read) 5608, with a record 109842; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 19 s; a: 3093 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 9 s; a: 1938 read, 10 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2291 read, 10 in I1; b: 0 in I1
- app-table: exit 0 9 s; a: 2338 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1165 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1810 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2489 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 894 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1072 read, 21 in I1; b: 0 in I1
- corpus: exit 0 89 s; a: 12107 read, 21 in I1; b: 0 in I1
- cprows: exit 0 14 s; a: 3881 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1515 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2349 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 639 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 782 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 782 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2110 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2448 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 9 s; a: 2398 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 8 s; a: 2471 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 609 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2334 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 8 s; a: 2388 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1812 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2314 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 53 s; a: 11947 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 3406 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2323 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2314 read, 13 in I1; b: 0 in I1
- odecore: exit 0 111 s; a: 19336 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 9 s; a: 2365 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 22 s; a: 6405 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 902 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 993 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …

## sagc: PASS

- no failing item; 0 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/runs/full-next/sagc*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments fe741ff5
- skipped: no src/*.c differs from d5d6167518

