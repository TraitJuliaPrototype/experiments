# Oracles: wrap2

Heads: julia ad32c3a416 (wt/wrap-julia) TraitWorld eee5c84 experiments 1bf3d7051+dirty vanilla 45b6d15e34

Run: es wrap2 2027-01-01T21:51:36+01:00 csp14c11 job 4243240 load 18.69 26.59 23.98 | julia ad32c3a416 (wt/wrap-julia) TraitWorld eee5c84 experiments 1bf3d7051 vanilla 45b6d15e34 | record | 21:55:05 all done (210 s) | 21:55:37 all done (242 s) | 21:56:35 all done (300 s) | 21:59:19 all done (463 s) | 22:00:14 all done (520 s) | 22:01:43 all done (608 s) | 22:03:55 all done (740 s) | # oracles wrap2 2027-01-01T22:03:58+01:00 csp14c11 job 4243354 load 25.57 35.18 30.92 | julia ad32c3a416 (wt/wrap-julia) TraitWorld eee5c84 experiments 1bf3d7051+dirty vanilla 45b6d15e34 | none | 22:03:58 all done (0 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (288 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 353 passed, 2 failed, 0 skipped (long) (740 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
PASS                         lib      files: 29 passed, 0 failed of 29 (140 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (520 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (210 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (242 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11680 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0) (608 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
KNOWN(1032, 1099, 299, 308)  record   509 known; NOT READ (code of a package image: 73001 invokes); cases 34; (a) I1 below 264, I1 settled 226, code instances 3116166, dynamic calls 79802, invokes whose target's code is not kept 73001, named 78852, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32495, read 423413, records whose code is not kept 121860, targets whose code is not kept 16861, the oracle's own code (not read) 5598, with a record 624663; (b) reader 4: both 103, checks 1580, record 202, record-only 99, verifier 122, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80 (463 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (300 s) [heads: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051]
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 288 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/corpus*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 740 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/gates*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- gates in force and stage gates: 353 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 140 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/lib*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 520 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/suites*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 210 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/mbuilds*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 242 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/base*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 608 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/scan*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- corpus: phiscan: 11680 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0)
- table: phiscan: 7185 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 67 optional (exit 0)
- report: phiscan: 11384 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 68 optional (exit 0)
- plot: phiscan: 8191 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 65 optional (exit 0)
- ode: phiscan: 12753 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 65 optional (exit 0)
- lib: phiscan: 4747 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 77 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:351 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:351 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 1099, 299, 308)

- 509 known; 463 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/record*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- **Not read:** NOT READ (code of a package image: 73001 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 226, code instances 3116166, dynamic calls 79802, invokes whose target's code is not kept 73001, named 78852, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32495, read 423413, records whose code is not kept 121860, targets whose code is not kept 16861, the oracle's own code (not read) 5598, with a record 624663; (b) reader 4: both 103, checks 1580, record 202, record-only 99, verifier 122, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 46 s; a: 19780 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 30 s; a: 18817 read, 3 in I1; b: 0 in I1
- app-report: exit 0 59 s; a: 20644 read, 3 in I1; b: 0 in I1
- app-table: exit 0 31 s; a: 15646 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 13 s; a: 13745 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 14 s; a: 14409 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 16 s; a: 14377 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 880 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1064 read, 21 in I1; b: 0 in I1
- corpus: exit 0 463 s; a: 35089 read, 32 in I1; b: 0 in I1
- cprows: exit 0 73 s; a: 14616 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1505 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 13 s; a: 14134 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 616 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 759 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 759 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 12 s; a: 13914 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 12 s; a: 14096 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 17 s; a: 14397 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 15 s; a: 14522 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 11 s; a: 13220 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 14 s; a: 14241 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 15 s; a: 14356 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 6 s; a: 1800 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 14 s; a: 14148 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 39 s; a: 18480 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 16 s; a: 15012 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 13 s; a: 14025 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 13 s; a: 14024 read, 9 in I1; b: 0 in I1
- odecore: exit 0 69 s; a: 24741 read, 2 in I1; b: 0 in I1
- sessionprogs: exit 0 71 s; a: 14180 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 36 s; a: 19551 read, 2 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 888 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 978 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`; `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`
- Known, 299 (106): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOContext{IOStream}, ::UnitRange{Int64}) | $(Expr(:invoke, MethodI` …
- Known, 308 (382): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## sagc: PASS

- no failing item; 300 s; logs `/p/projects/coen/julia-trait-bound/wt/wrap-exp/implementation/oracle-runs/wrap2/sagc*`
- heads of this verdict: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051 (**differ from the run's: julia ad32c3a416 TraitWorld eee5c84 experiments 1bf3d7051+dirty**)
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

