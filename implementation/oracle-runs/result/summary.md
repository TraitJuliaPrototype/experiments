# Oracles: result

Heads: julia c0a5a52726 (wt/result-julia) TraitWorld 5c1b041 experiments d4f520f29 vanilla 45b6d15e34

Run: 9 (wt/result-julia) TraitWorld 5c1b041 experiments ba01b0957 vanilla 45b6d15e34 | sagc | 23:04:04 all done (287 s) | # oracles result 2027-01-01T23:44:14+01:00 csp14c05 job 4244844 load 34.68 34.52 37.74 | julia c0a5a52726 (wt/result-julia) TraitWorld 5c1b041 experiments d4f520f29 vanilla 45b6d15e34 | record | # oracles result 2027-01-01T23:44:14+01:00 csp14c06 job 4244843 load 51.89 59.45 61.58 | julia c0a5a52726 (wt/result-julia) TraitWorld 5c1b041 experiments d4f520f29 vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan sagc | 23:52:00 all done (466 s) | 23:56:37 all done (743 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (220 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 361 passed, 2 failed, 0 skipped (long) (677 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (95 s)
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (525 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (218 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (263 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11683 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 90 optional (exit 0) (620 s)
KNOWN(1032, 1099, 299, 308)  record   505 known; NOT READ (code of a package image: 73186 invokes); cases 34; (a) I1 below 264, I1 settled 222, code instances 3121220, dynamic calls 78590, invokes whose target's code is not kept 73186, named 77644, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32488, read 423828, records whose code is not kept 121355, targets whose code is not kept 16858, the oracle's own code (not read) 5627, with a record 624934; (b) reader 4: both 105, checks 1580, record 204, record-only 99, verifier 124, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80 (466 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (282 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 220 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/corpus*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 677 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/gates*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- gates in force and stage gates: 361 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 95 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/lib*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 525 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/suites*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 218 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/mbuilds*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 263 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/base*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 620 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/scan*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- corpus: phiscan: 11683 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 90 optional (exit 0)
- table: phiscan: 7190 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 83 optional (exit 0)
- report: phiscan: 11389 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 84 optional (exit 0)
- plot: phiscan: 8196 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 81 optional (exit 0)
- ode: phiscan: 12758 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 81 optional (exit 0)
- lib: phiscan: 4835 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 93 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:351 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:351 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 1099, 299, 308)

- 505 known; 466 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/record*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- **Not read:** NOT READ (code of a package image: 73186 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 222, code instances 3121220, dynamic calls 78590, invokes whose target's code is not kept 73186, named 77644, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32488, read 423828, records whose code is not kept 121355, targets whose code is not kept 16858, the oracle's own code (not read) 5627, with a record 624934; (b) reader 4: both 105, checks 1580, record 204, record-only 99, verifier 124, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 50 s; a: 19817 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 49 s; a: 18874 read, 3 in I1; b: 0 in I1
- app-report: exit 0 53 s; a: 20604 read, 3 in I1; b: 0 in I1
- app-table: exit 0 31 s; a: 15670 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 13 s; a: 13781 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 14 s; a: 14440 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 16 s; a: 14410 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 887 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1069 read, 21 in I1; b: 0 in I1
- corpus: exit 0 465 s; a: 34711 read, 31 in I1; b: 0 in I1
- cprows: exit 0 75 s; a: 14683 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1505 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 66 s; a: 14170 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 629 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 768 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 768 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 12 s; a: 13949 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 13 s; a: 14130 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 18 s; a: 14431 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 16 s; a: 14542 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 11 s; a: 13254 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 14 s; a: 14281 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 15 s; a: 14390 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 6 s; a: 1819 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 15 s; a: 14174 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 40 s; a: 18502 read, 23 in I1; b: 0 in I1
- fc1-p7: exit 0 16 s; a: 15042 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 13 s; a: 14060 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 13 s; a: 14058 read, 9 in I1; b: 0 in I1
- odecore: exit 0 135 s; a: 24803 read, 2 in I1; b: 0 in I1
- sessionprogs: exit 0 74 s; a: 14212 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 96 s; a: 19526 read, 2 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 888 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 981 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`; `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`
- Known, 299 (106): `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOContext{IOStream}, ::UnitRange{Int64}) | $(Expr(:invoke, MethodI`; `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOStream, ::UnitRange{Int64}) | $(Expr(:invoke, MethodInstance for`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte` …
- Known, 308 (378): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## sagc: PASS

- no failing item; 282 s; logs `/p/projects/coen/julia-trait-bound/wt/result-exp/implementation/oracle-runs/result/sagc*`
- heads of this verdict: julia c0a5a52726 TraitWorld 5c1b041 experiments d4f520f29
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

