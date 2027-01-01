# Oracles: result

Heads: julia f493fafdd4 (wt/result-julia) TraitWorld 2d0ddaa experiments a7172108f vanilla 45b6d15e34

Run: 5b6d15e34 | corpus gates lib suites mbuilds base scan sagc | 18:38:59 all done (505 s) | 18:41:20 all done (646 s) | # oracles result 2027-01-01T19:02:27+01:00 csp14c07 job 4241232 load 69.20 71.11 50.38 | julia f493fafdd4 (wt/result-julia) TraitWorld 2d0ddaa experiments a7172108f vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan sagc | # oracles result 2027-01-01T19:02:27+01:00 csp14c05 job 4241233 load 49.80 45.15 37.83 | julia f493fafdd4 (wt/result-julia) TraitWorld 2d0ddaa experiments a7172108f vanilla 45b6d15e34 | record | 19:10:29 all done (482 s) | 19:14:50 all done (743 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (220 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 352 passed, 2 failed, 0 skipped (long) (607 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (93 s)
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (525 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (218 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (262 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11685 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 90 optional (exit 0) (637 s)
KNOWN(1032, 1099, 299, 308)  record   505 known; NOT READ (code of a package image: 73465 invokes); cases 34; (a) I1 below 264, I1 settled 222, code instances 3123692, dynamic calls 79146, invokes whose target's code is not kept 73465, named 78200, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32683, read 424107, records whose code is not kept 121543, targets whose code is not kept 16900, the oracle's own code (not read) 5629, with a record 625065; (b) reader 4: both 105, checks 1583, record 204, record-only 99, verifier 124, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80 (482 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (271 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 220 s; logs `implementation/oracle-runs/result/corpus*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 607 s; logs `implementation/oracle-runs/result/gates*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- gates in force and stage gates: 352 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 93 s; logs `implementation/oracle-runs/result/lib*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 525 s; logs `implementation/oracle-runs/result/suites*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 218 s; logs `implementation/oracle-runs/result/mbuilds*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 262 s; logs `implementation/oracle-runs/result/base*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 637 s; logs `implementation/oracle-runs/result/scan*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- corpus: phiscan: 11685 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 90 optional (exit 0)
- table: phiscan: 7191 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 83 optional (exit 0)
- report: phiscan: 11390 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 84 optional (exit 0)
- plot: phiscan: 8196 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 81 optional (exit 0)
- ode: phiscan: 12822 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 81 optional (exit 0)
- lib: phiscan: 4835 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 93 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:350 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:350 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 1099, 299, 308)

- 505 known; 482 s; logs `implementation/oracle-runs/result/record*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- **Not read:** NOT READ (code of a package image: 73465 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 222, code instances 3123692, dynamic calls 79146, invokes whose target's code is not kept 73465, named 78200, operation (compiler §2.7: no fault) 724, other direction: dynamic where the code dispatches nothing 32683, read 424107, records whose code is not kept 121543, targets whose code is not kept 16900, the oracle's own code (not read) 5629, with a record 625065; (b) reader 4: both 105, checks 1583, record 204, record-only 99, verifier 124, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 50 s; a: 19833 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 33 s; a: 18828 read, 3 in I1; b: 0 in I1
- app-report: exit 0 64 s; a: 20647 read, 3 in I1; b: 0 in I1
- app-table: exit 0 31 s; a: 15665 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 13 s; a: 13767 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 14 s; a: 14426 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 16 s; a: 14408 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 5 s; a: 884 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1076 read, 21 in I1; b: 0 in I1
- corpus: exit 0 481 s; a: 35056 read, 31 in I1; b: 0 in I1
- cprows: exit 0 75 s; a: 14633 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1516 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 14 s; a: 14157 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 626 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 764 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 764 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 13 s; a: 13945 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 13 s; a: 14123 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 18 s; a: 14426 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 16 s; a: 14538 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 12 s; a: 13250 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 14 s; a: 14263 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 16 s; a: 14385 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 6 s; a: 1819 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 15 s; a: 14182 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 41 s; a: 18498 read, 23 in I1; b: 0 in I1
- fc1-p7: exit 0 16 s; a: 15047 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 13 s; a: 14050 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 14 s; a: 14050 read, 9 in I1; b: 0 in I1
- odecore: exit 0 73 s; a: 24811 read, 2 in I1; b: 0 in I1
- sessionprogs: exit 0 74 s; a: 14200 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 37 s; a: 19576 read, 2 in I1; b: 0 in I1
- w195a-p308: exit 0 4 s; a: 902 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 992 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`; `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`
- Known, 299 (106): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC` …
- Known, 308 (378): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## sagc: PASS

- no failing item; 271 s; logs `implementation/oracle-runs/result/sagc*`
- heads of this verdict: julia f493fafdd4 TraitWorld 2d0ddaa experiments a7172108f
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

