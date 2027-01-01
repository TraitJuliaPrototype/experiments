# Oracles: tjoin

Heads: julia f8d7124bbc (wt/tjoin-julia) TraitWorld eee5c84 experiments 96d63d5c9 vanilla 45b6d15e34

Run: 5b6d15e34 | record | # oracles tjoin 2027-01-01T12:50:20+01:00 csp14c04 job 4238379 load 38.52 37.49 37.35 | julia f8d7124bbc (wt/tjoin-julia) TraitWorld eee5c84 experiments 96d63d5c9 vanilla 45b6d15e34 | suites mbuilds | 12:58:04 all done (464 s) | 13:00:41 all done (621 s) | 13:02:36 all done (738 s) | 13:02:38 all done (738 s) | # oracles tjoin 2027-01-01T13:02:43+01:00 csp14c02 job 4238387 load 116.89 117.18 117.22 | julia f8d7124bbc (wt/tjoin-julia) TraitWorld eee5c84 experiments 96d63d5c9 vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan record sagc | 13:02:43 all done (0 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (129 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 348 passed, 2 failed, 0 skipped (long) (738 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (141 s)
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (521 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (217 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (254 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11678 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0) (621 s)
KNOWN(1032, 1099, 299, 308)  record   509 known; NOT READ (code of a package image: 72728 invokes); cases 34; (a) I1 below 264, I1 settled 226, code instances 3119425, dynamic calls 79202, invokes whose target's code is not kept 72728, named 78252, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32285, read 422995, records whose code is not kept 121979, targets whose code is not kept 16891, the oracle's own code (not read) 5582, with a record 624341; (b) reader 4: both 103, checks 1583, record 202, record-only 99, verifier 122, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80 (464 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (273 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 129 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/corpus*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 738 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/gates*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- gates in force and stage gates: 348 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 141 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/lib*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 521 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/suites*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 217 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/mbuilds*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 254 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/base*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 621 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/scan*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- corpus: phiscan: 11678 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0)
- table: phiscan: 7186 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 67 optional (exit 0)
- report: phiscan: 11385 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 68 optional (exit 0)
- plot: phiscan: 8191 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 65 optional (exit 0)
- ode: phiscan: 12817 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 65 optional (exit 0)
- lib: phiscan: 4747 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 77 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:350 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:350 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 1099, 299, 308)

- 509 known; 464 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/record*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- **Not read:** NOT READ (code of a package image: 72728 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 226, code instances 3119425, dynamic calls 79202, invokes whose target's code is not kept 72728, named 78252, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32285, read 422995, records whose code is not kept 121979, targets whose code is not kept 16891, the oracle's own code (not read) 5582, with a record 624341; (b) reader 4: both 103, checks 1583, record 202, record-only 99, verifier 122, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 48 s; a: 19811 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 32 s; a: 18808 read, 3 in I1; b: 0 in I1
- app-report: exit 0 61 s; a: 20641 read, 3 in I1; b: 0 in I1
- app-table: exit 0 30 s; a: 15648 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 14 s; a: 13745 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 14 s; a: 14406 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 15 s; a: 14378 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 876 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1061 read, 21 in I1; b: 0 in I1
- corpus: exit 0 463 s; a: 34730 read, 32 in I1; b: 0 in I1
- cprows: exit 0 73 s; a: 14604 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1503 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 13 s; a: 14109 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 619 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 750 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 750 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 13 s; a: 13913 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 13 s; a: 14089 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 18 s; a: 14395 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 16 s; a: 14509 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 11 s; a: 13219 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 15 s; a: 14249 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 15 s; a: 14354 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 5 s; a: 1829 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 15 s; a: 14146 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 40 s; a: 18475 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 16 s; a: 15012 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 13 s; a: 14028 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 13 s; a: 14016 read, 9 in I1; b: 0 in I1
- odecore: exit 0 70 s; a: 24783 read, 2 in I1; b: 0 in I1
- sessionprogs: exit 0 71 s; a: 14206 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 37 s; a: 19490 read, 2 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 882 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 961 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`; `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`
- Known, 299 (106): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC` …
- Known, 308 (382): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## sagc: PASS

- no failing item; 273 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/sagc*`
- heads of this verdict: julia f8d7124bbc TraitWorld eee5c84 experiments 96d63d5c9
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

