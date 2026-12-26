# Oracles: csw

Heads: julia c45688476e (wt/cycle-julia) TraitWorld bbb971a experiments cf8854f25 vanilla 45b6d15e34

Run: 5b6d15e34 | scan sagc | # oracles csw 2026-12-26T04:03:24+01:00 csp14c03 job 4165071 load 71.88 67.91 65.28 | julia c45688476e (wt/cycle-julia) TraitWorld bbb971a experiments cf8854f25 vanilla 45b6d15e34 | record | # oracles csw 2026-12-26T04:03:24+01:00 csp14c02 job 4165070 load 88.83 85.87 84.97 | julia c45688476e (wt/cycle-julia) TraitWorld bbb971a experiments cf8854f25 vanilla 45b6d15e34 | suites | 04:06:27 all done (183 s) | 04:09:33 all done (369 s) | 04:12:17 all done (533 s) | 04:14:02 all done (638 s) | 04:16:37 all done (793 s) | 04:19:27 all done (963 s) | 04:25:15 all done (1311 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   118 known; rows: 366 of 484 pass; 118 expected failures of a deviation row (exit 0) (638 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 317 passed, 3 failed, 0 skipped (long) (1311 s)
KNOWN(309)                   lib      1 known; files: 28 passed, 1 failed of 29 (102 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 51f65f7): exit 0 |TraitDifferentialEquations tests passed (533 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (183 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (267 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14680 codes, 0 sites (0 disjoint, 0 wider), 100 tested, 55 optional (exit 0) (963 s)
KNOWN(1032, 299, 308, 969, T-207, T-208, T-248) record   670 known; NOT READ (code of a package image: 60598 invokes); cases 34; (a) I1 below 243, I1 settled 324, code instances 2906330, dynamic calls 64003, invokes whose target's code is not kept 60598, named 62961, operation (compiler §2.7: no fault) 718, other direction: dynamic where the code dispatches nothing 15838, read 295005, records whose code is not kept 54588, targets whose code is not kept 12432, the oracle's own code (not read) 5563, with a record 393338; (b) reader 4: both 324803, checks 988, record 381274, record-only 56471, verifier 324906, verifier-only 103; record only by class: package: in a frame the build has 690, package: past a row the record leaves to dispatch (open issue 286) 55673, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 85 (793 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (256 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 118 known; 638 s; logs `csw/corpus*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- rows: 366 of 484 pass; 118 expected failures of a deviation row (exit 0)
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
- Known, T-247 (63): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …
- Exceptions that matched nothing (stale?): T-247 `^CF8 XFAIL \(T-247\)$`

## gates: FAIL

- 1 unexpected; 1311 s; logs `csw/gates*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- gates in force and stage gates: 317 passed, 3 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n257_nothing_unsaid.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 102 s; logs `csw/lib*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- files: 28 passed, 1 failed of 29
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 533 s; logs `csw/suites*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- tde (TDE 51f65f7): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 183 s; logs `csw/mbuilds*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 267 s; logs `csw/base*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 963 s; logs `csw/scan*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- corpus: phiscan: 14680 codes, 0 sites (0 disjoint, 0 wider), 100 tested, 55 optional (exit 0)
- table: phiscan: 6011 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 10151 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7010 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11701 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3466 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(1032, 299, 308, 969, T-207, T-208, T-248)

- 670 known; 793 s; logs `csw/record*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- **Not read:** NOT READ (code of a package image: 60598 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 243, I1 settled 324, code instances 2906330, dynamic calls 64003, invokes whose target's code is not kept 60598, named 62961, operation (compiler §2.7: no fault) 718, other direction: dynamic where the code dispatches nothing 15838, read 295005, records whose code is not kept 54588, targets whose code is not kept 12432, the oracle's own code (not read) 5563, with a record 393338; (b) reader 4: both 324803, checks 988, record 381274, record-only 56471, verifier 324906, verifier-only 103; record only by class: package: in a frame the build has 690, package: past a row the record leaves to dispatch (open issue 286) 55673, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 85
- app-ode: exit 0 53 s; a: 13613 read, 3 in I1; b: 0 in I1
- app-plot: exit 0 40 s; a: 12392 read, 3 in I1; b: 0 in I1
- app-report: exit 0 60 s; a: 14065 read, 3 in I1; b: 0 in I1
- app-table: exit 0 23 s; a: 9296 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 10 s; a: 7663 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 11 s; a: 8233 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 13 s; a: 8467 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 875 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1053 read, 21 in I1; b: 0 in I1
- corpus: exit 0 792 s; a: 38648 read, 76 in I1; b: 81 in I1
- cprows: exit 0 40 s; a: 9313 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1497 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 11 s; a: 7933 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 623 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 756 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 756 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 9 s; a: 7717 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 7885 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 14 s; a: 8364 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 13 s; a: 8476 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 9 s; a: 7125 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 11 s; a: 8110 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 12 s; a: 8326 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 6 s; a: 1777 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 11 s; a: 7963 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 64 s; a: 18061 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 8880 read, 26 in I1; b: 0 in I1
- fc1-p8: exit 0 10 s; a: 7834 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 10 s; a: 7824 read, 9 in I1; b: 0 in I1
- odecore: exit 0 142 s; a: 28251 read, 60 in I1; b: 3 in I1
- sessionprogs: exit 0 35 s; a: 7968 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 31 s; a: 13407 read, 1 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 880 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 974 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 299 (216): `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOStrea`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC` …
- Known, 308 (350): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Known, 969 (3): `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`; `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`; `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (77): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at multidimensional.jl:531 in MethodInstance for Base.IteratorsMD._splitrest(::Tuple{Vararg{Bool}}, ::Tuple{Bool}) pc 7: the` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`

## sagc: PASS

- no failing item; 256 s; logs `csw/sagc*`
- heads of this verdict: julia c45688476e TraitWorld bbb971a experiments cf8854f25
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

