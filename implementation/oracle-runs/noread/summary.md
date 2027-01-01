# Oracles: orc-out

Heads: julia 520eafd917 (wt/noread-julia) TraitWorld 3906902 experiments 0f37d17d9 vanilla 45b6d15e34

Run: a) TraitWorld 3906902 experiments 0f37d17d9 vanilla 45b6d15e34 | lib suites mbuilds base | # oracles noread 2027-01-01T23:21:32+01:00 csp14c05 job 4244585 load 45.53 43.09 41.65 | julia 520eafd917 (wt/noread-julia) TraitWorld 3906902 experiments 0f37d17d9 vanilla 45b6d15e34 | corpus scan | 23:21:58 all done (956 s) | # oracles noread 2027-01-01T23:23:16+01:00 csp14c05 job 4244602 load 56.58 46.78 43.07 | julia 520eafd917 (wt/noread-julia) TraitWorld 3906902 experiments 0f37d17d9 vanilla 45b6d15e34 | record sagc | 23:27:52 all done (379 s) | 23:28:21 all done (304 s) | 23:30:16 all done (525 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (154 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 350 passed, 2 failed, 0 skipped (long) (956 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (112 s)
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (338 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (187 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (243 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11339 codes, 0 sites (0 disjoint, 0 wider), 60 tested, 72 optional (exit 0) (379 s)
KNOWN(1032, 1099, 299, 308)  record   492 known; NOT READ (code of a package image: 71606 invokes); cases 34; (a) I1 below 264, I1 settled 209, code instances 3062027, dynamic calls 43989, invokes whose target's code is not kept 71606, named 43058, operation (compiler §2.7: no fault) 722, other direction: dynamic where the code dispatches nothing 16592, read 382114, records whose code is not kept 111020, targets whose code is not kept 16285, the oracle's own code (not read) 5596, with a record 563001; (b) reader 4: both 102, checks 4955, record 200, record-only 98, verifier 121, verifier-only 19; record only by class: program: in a frame the build has 18, program: past a row the record leaves to dispatch (open issue 286) 80 (304 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (273 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 154 s; logs `/p/tmp/hellmann/tw/noread/orc-out/corpus*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 956 s; logs `/p/tmp/hellmann/tw/noread/orc-out/gates*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- gates in force and stage gates: 350 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 112 s; logs `/p/tmp/hellmann/tw/noread/orc-out/lib*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 338 s; logs `/p/tmp/hellmann/tw/noread/orc-out/suites*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 187 s; logs `/p/tmp/hellmann/tw/noread/orc-out/mbuilds*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 243 s; logs `/p/tmp/hellmann/tw/noread/orc-out/base*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 379 s; logs `/p/tmp/hellmann/tw/noread/orc-out/scan*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- corpus: phiscan: 11339 codes, 0 sites (0 disjoint, 0 wider), 60 tested, 72 optional (exit 0)
- table: phiscan: 6851 codes, 0 sites (0 disjoint, 0 wider), 58 tested, 65 optional (exit 0)
- report: phiscan: 11044 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 66 optional (exit 0)
- plot: phiscan: 7841 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 63 optional (exit 0)
- ode: phiscan: 12464 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 63 optional (exit 0)
- lib: phiscan: 4406 codes, 0 sites (0 disjoint, 0 wider), 66 tested, 75 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:350 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:350 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 1099, 299, 308)

- 492 known; 304 s; logs `/p/tmp/hellmann/tw/noread/orc-out/record*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- **Not read:** NOT READ (code of a package image: 71606 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 209, code instances 3062027, dynamic calls 43989, invokes whose target's code is not kept 71606, named 43058, operation (compiler §2.7: no fault) 722, other direction: dynamic where the code dispatches nothing 16592, read 382114, records whose code is not kept 111020, targets whose code is not kept 16285, the oracle's own code (not read) 5596, with a record 563001; (b) reader 4: both 102, checks 4955, record 200, record-only 98, verifier 121, verifier-only 19; record only by class: program: in a frame the build has 18, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 41 s; a: 18336 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 44 s; a: 17377 read, 3 in I1; b: 0 in I1
- app-report: exit 0 48 s; a: 19235 read, 3 in I1; b: 0 in I1
- app-table: exit 0 22 s; a: 14297 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 12 s; a: 12363 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 14 s; a: 13020 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 15 s; a: 12995 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 5 s; a: 885 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1058 read, 21 in I1; b: 0 in I1
- corpus: exit 0 217 s; a: 25115 read, 17 in I1; b: 0 in I1
- cprows: exit 0 72 s; a: 13204 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1496 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 13 s; a: 12648 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 2 s; a: 628 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 761 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 761 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 11 s; a: 12442 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 13 s; a: 12609 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 16 s; a: 13015 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 15 s; a: 13128 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 11 s; a: 11841 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 14 s; a: 12766 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 15 s; a: 12976 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 6 s; a: 1812 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 14 s; a: 12665 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 47 s; a: 24595 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 16 s; a: 13522 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 12 s; a: 12552 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 12 s; a: 12534 read, 9 in I1; b: 0 in I1
- odecore: exit 0 61 s; a: 22142 read, 1 in I1; b: 0 in I1
- sessionprogs: exit 0 69 s; a: 12705 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 27 s; a: 14783 read, 1 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 886 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 962 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`; `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`
- Known, 299 (106): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte` …
- Known, 308 (365): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## sagc: PASS

- no failing item; 273 s; logs `/p/tmp/hellmann/tw/noread/orc-out/sagc*`
- heads of this verdict: julia 520eafd917 TraitWorld 3906902 experiments 0f37d17d9
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

