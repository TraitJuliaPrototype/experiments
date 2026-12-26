# Oracles: sole

Heads: julia b0e918e1c4 (wt/sole-julia) TraitWorld f79bda2 experiments c64ee3009 vanilla 45b6d15e34

Run: rld f79bda2 experiments c64ee3009 vanilla 45b6d15e34 | suites mbuilds | # oracles sole 2026-12-26T17:04:22+01:00 csp14c06 job 4167891 load 30.20 25.57 29.52 | julia b0e918e1c4 (wt/sole-julia) TraitWorld f79bda2 experiments c64ee3009 vanilla 45b6d15e34 | base scan | # oracles sole 2026-12-26T17:04:22+01:00 csp14c06 job 4167889 load 30.20 25.57 29.52 | julia b0e918e1c4 (wt/sole-julia) TraitWorld f79bda2 experiments c64ee3009 vanilla 45b6d15e34 | record sagc | 17:07:12 all done (170 s) | 17:13:45 all done (563 s) | 17:14:24 all done (602 s) | 17:15:54 all done (692 s) | 17:28:53 all done (1471 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (170 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 335 passed, 2 failed, 0 skipped (long) (1470 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (138 s)
KNOWN(E-373)                 suites   2 known; tde (TDE c6bc275): exit 0 |TraitDifferentialEquations tests passed (407 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (195 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (247 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11671 codes, 0 sites (0 disjoint, 0 wider), 82 tested, 74 optional (exit 0) (692 s)
KNOWN(1032, 1099, 299, 308)  record   528 known; NOT READ (code of a package image: 71553 invokes); cases 34; (a) I1 below 264, I1 settled 245, code instances 3110790, dynamic calls 77491, invokes whose target's code is not kept 71553, named 76522, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 35221, read 417188, records whose code is not kept 116630, targets whose code is not kept 16533, the oracle's own code (not read) 5631, with a record 611068; (b) reader 4: both 104, checks 1539, record 203, record-only 99, verifier 123, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80 (563 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (256 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 170 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/corpus*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 1470 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/gates*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- gates in force and stage gates: 335 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 138 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/lib*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 407 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/suites*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- tde (TDE c6bc275): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 195 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/mbuilds*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 247 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/base*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 692 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/scan*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- corpus: phiscan: 11671 codes, 0 sites (0 disjoint, 0 wider), 82 tested, 74 optional (exit 0)
- table: phiscan: 7155 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 67 optional (exit 0)
- report: phiscan: 11354 codes, 0 sites (0 disjoint, 0 wider), 82 tested, 68 optional (exit 0)
- plot: phiscan: 8187 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 65 optional (exit 0)
- ode: phiscan: 12818 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 65 optional (exit 0)
- lib: phiscan: 4620 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 77 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 1099, 299, 308)

- 528 known; 563 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/record*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- **Not read:** NOT READ (code of a package image: 71553 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 245, code instances 3110790, dynamic calls 77491, invokes whose target's code is not kept 71553, named 76522, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 35221, read 417188, records whose code is not kept 116630, targets whose code is not kept 16533, the oracle's own code (not read) 5631, with a record 611068; (b) reader 4: both 104, checks 1539, record 203, record-only 99, verifier 123, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 42 s; a: 17684 read, 3 in I1; b: 0 in I1
- app-plot: exit 0 19 s; a: 18656 read, 3 in I1; b: 0 in I1
- app-report: exit 0 51 s; a: 20444 read, 3 in I1; b: 0 in I1
- app-table: exit 0 33 s; a: 15455 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 13 s; a: 13593 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 14 s; a: 14156 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 16 s; a: 14319 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 884 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1072 read, 21 in I1; b: 0 in I1
- corpus: exit 0 561 s; a: 36270 read, 26 in I1; b: 0 in I1
- cprows: exit 0 70 s; a: 14442 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1518 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 13 s; a: 13956 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 633 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 765 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 765 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 12 s; a: 13750 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 13 s; a: 13920 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 17 s; a: 14228 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 15 s; a: 14348 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 11 s; a: 13073 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 14 s; a: 14075 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 15 s; a: 14190 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 5 s; a: 1788 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 15 s; a: 13979 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 40 s; a: 18550 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 15 s; a: 14837 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 13 s; a: 13852 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 13 s; a: 13849 read, 9 in I1; b: 0 in I1
- odecore: exit 0 60 s; a: 25345 read, 32 in I1; b: 0 in I1
- sessionprogs: exit 0 68 s; a: 14004 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 27 s; a: 16894 read, 1 in I1; b: 0 in I1
- w195a-p308: exit 0 4 s; a: 902 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 992 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`; `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`
- Known, 299 (106): `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOStrea`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre` …
- Known, 308 (401): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a corpus settled Main\.N_CF20\.take pc 3: a generic call of (eltype|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## sagc: PASS

- no failing item; 256 s; logs `/p/projects/coen/julia-trait-bound/wt/sole-exp/implementation/oracle-runs/sole/sagc*`
- heads of this verdict: julia b0e918e1c4 TraitWorld f79bda2 experiments c64ee3009
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

