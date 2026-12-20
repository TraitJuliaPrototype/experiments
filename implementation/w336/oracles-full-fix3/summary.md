# Oracles: oracles-full

Heads: julia af33057c89 (wt/w336-julia) TraitWorld 47e4f2b experiments 758452d4 vanilla 45b6d15e34

Run: # oracles w336-full 2026-12-20T16:29:55+01:00 csp14c01 job 4095349 load 72.25 65.14 60.57 | julia af33057c89 (wt/w336-julia) TraitWorld 47e4f2b experiments 758452d4 vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan record sagc | 16:44:08 all done (853 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (81 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 176 passed, 1 failed, 0 skipped (long) (372 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (91 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (435 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (418 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (275 s)
KNOWN(301, E-615)            scan     4 known; corpus: phiscan: 3793 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 32 optional (exit 0) (261 s)
KNOWN(299, 308)              record   703 known; NOT READ (code of a package image: 33026 invokes); cases 34; (a) I1 below 317, I1 settled 386, code instances 2660624, dynamic calls 68498, invokes whose target's code is not kept 33026, named 67391, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9187, read 108838, records whose code is not kept 1275, targets whose code is not kept 4142, the oracle's own code (not read) 5606, with a record 110669; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (184 s)
FAIL                         sagc     1 unexpected; 1 files against 0d77133d45: checked: 1 files; findings: 1 (exit 0) (56 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 81 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/corpus*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: KNOWN(289)

- 1 known; 372 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/gates*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- gates in force and stage gates: 176 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 91 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/lib*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 435 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/suites*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 418 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/mbuilds*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 275 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/base*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(301, E-615)

- 4 known; 261 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/scan*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- corpus: phiscan: 3793 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 32 optional (exit 0)
- table: phiscan: 4908 codes, 1 sites (1 disjoint, 0 wider), 15 tested, 20 optional (exit 0)
- report: phiscan: 8920 codes, 1 sites (1 disjoint, 0 wider), 21 tested, 21 optional (exit 0)
- plot: phiscan: 6131 codes, 0 sites (0 disjoint, 0 wider), 17 tested, 20 optional (exit 0)
- ode: phiscan: 11479 codes, 2 sites (0 disjoint, 2 wider), 51 tested, 22 optional (exit 0)
- lib: phiscan: 2756 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 35 optional (exit 0)
- Known, 301 (2): `scan table: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitCS`; `scan report: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitC`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308)

- 703 known; 184 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/record*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- **Not read:** NOT READ (code of a package image: 33026 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2660624, dynamic calls 68498, invokes whose target's code is not kept 33026, named 67391, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9187, read 108838, records whose code is not kept 1275, targets whose code is not kept 4142, the oracle's own code (not read) 5606, with a record 110669; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 20 s; a: 3123 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 8 s; a: 1980 read, 10 in I1; b: 0 in I1
- app-report: exit 0 11 s; a: 2330 read, 10 in I1; b: 0 in I1
- app-table: exit 0 9 s; a: 2377 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1170 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1825 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2505 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 889 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1077 read, 21 in I1; b: 0 in I1
- corpus: exit 0 96 s; a: 12120 read, 21 in I1; b: 0 in I1
- cprows: exit 0 14 s; a: 3912 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1522 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 2374 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 634 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 781 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 781 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2150 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 2473 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2423 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2495 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 635 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2352 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2420 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1818 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 9 s; a: 2340 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 54 s; a: 11965 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3424 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2346 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2337 read, 13 in I1; b: 0 in I1
- odecore: exit 0 119 s; a: 19524 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 9 s; a: 2403 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 24 s; a: 6424 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 911 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 998 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 259: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …

## sagc: FAIL

- 1 unexpected; 56 s; logs `/p/projects/coen/julia-trait-bound/wt/w336-exp/implementation/w336/oracles-full/sagc*`
- heads of this verdict: julia af33057c89 TraitWorld 47e4f2b experiments 758452d4
- 1 files against 0d77133d45: checked: 1 files; findings: 1 (exit 0)
- **Unexpected (1):**
  - `sagc gf.c: 1 findings`

