# Oracles: own

Heads: julia 6ae09a5637 (wt/own-julia) TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty vanilla 45b6d15e34

Run: 637 (wt/own-julia) TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty vanilla 45b6d15e34 | corpus gates lib | # oracles own 2026-12-26T21:22:54+01:00 csp14c02 job 4168575 load 81.94 81.52 85.56 | julia 6ae09a5637 (wt/own-julia) TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty vanilla 45b6d15e34 | record | # oracles own 2026-12-26T21:22:59+01:00 csp14c05 job 4168577 load 27.76 26.17 32.42 | julia 6ae09a5637 (wt/own-julia) TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty vanilla 45b6d15e34 | suites mbuilds base scan sagc | 21:33:12 all done (618 s) | 21:34:13 all done (674 s) | 21:36:21 all done (811 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (162 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 338 passed, 2 failed, 0 skipped (long) (811 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (160 s)
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (378 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (220 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (255 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11683 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0) (674 s)
KNOWN(1032, 1099, 299, 308)  record   509 known; NOT READ (code of a package image: 73718 invokes); cases 34; (a) I1 below 264, I1 settled 226, code instances 3116294, dynamic calls 77538, invokes whose target's code is not kept 73718, named 76588, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32676, read 423940, records whose code is not kept 119851, targets whose code is not kept 16896, the oracle's own code (not read) 5635, with a record 623127; (b) reader 4: both 103, checks 1552, record 202, record-only 99, verifier 122, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80 (618 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (271 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 162 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/corpus*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 811 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/gates*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- gates in force and stage gates: 338 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 160 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/lib*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 378 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/suites*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 1885688): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 220 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/mbuilds*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 255 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/base*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 674 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/scan*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- corpus: phiscan: 11683 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0)
- table: phiscan: 7156 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 67 optional (exit 0)
- report: phiscan: 11355 codes, 0 sites (0 disjoint, 0 wider), 82 tested, 68 optional (exit 0)
- plot: phiscan: 8190 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 65 optional (exit 0)
- ode: phiscan: 12808 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 65 optional (exit 0)
- lib: phiscan: 4748 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 77 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 1099, 299, 308)

- 509 known; 618 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/record*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- **Not read:** NOT READ (code of a package image: 73718 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 226, code instances 3116294, dynamic calls 77538, invokes whose target's code is not kept 73718, named 76588, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32676, read 423940, records whose code is not kept 119851, targets whose code is not kept 16896, the oracle's own code (not read) 5635, with a record 623127; (b) reader 4: both 103, checks 1552, record 202, record-only 99, verifier 122, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 55 s; a: 19886 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 36 s; a: 18887 read, 3 in I1; b: 0 in I1
- app-report: exit 0 70 s; a: 20650 read, 3 in I1; b: 0 in I1
- app-table: exit 0 34 s; a: 15662 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 13 s; a: 13816 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 15 s; a: 14471 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 17 s; a: 14432 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 884 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1068 read, 21 in I1; b: 0 in I1
- corpus: exit 0 616 s; a: 34956 read, 32 in I1; b: 0 in I1
- cprows: exit 0 78 s; a: 14663 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1512 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 14 s; a: 14192 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 640 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 776 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 13 s; a: 13991 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 14 s; a: 14161 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 18 s; a: 14462 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 17 s; a: 14568 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 12 s; a: 13308 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 15 s; a: 14314 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 16 s; a: 14424 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 6 s; a: 1810 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 16 s; a: 14207 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 45 s; a: 18490 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 17 s; a: 15067 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 14 s; a: 14093 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 13 s; a: 14088 read, 9 in I1; b: 0 in I1
- odecore: exit 0 76 s; a: 24820 read, 2 in I1; b: 0 in I1
- sessionprogs: exit 0 76 s; a: 14236 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 38 s; a: 18746 read, 2 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 899 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 985 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`; `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`
- Known, 299 (106): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOContext{IOStream}, ::UnitRange{Int64}) | $(Expr(:invoke, MethodI` …
- Known, 308 (382): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## sagc: PASS

- no failing item; 271 s; logs `/p/projects/coen/julia-trait-bound/wt/own-exp/implementation/oracle-runs/own/sagc*`
- heads of this verdict: julia 6ae09a5637 TraitWorld 4a29fc0 experiments 9b4e0f3dc+dirty
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

