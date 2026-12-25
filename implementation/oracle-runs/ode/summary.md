# Oracles: ode

Heads: julia fcec20aeef (wt/rec-julia) TraitWorld 4dedaf4 experiments fe332bb6+dirty vanilla 45b6d15e34

Run: ode 2026-12-25T11:47:17+01:00 csp14c04 job 4161125 load 80.35 90.10 83.59 | julia fcec20aeef (wt/rec-julia) TraitWorld 4dedaf4 experiments fe332bb6+dirty vanilla 45b6d15e34 | suites | # oracles ode 2026-12-25T11:47:17+01:00 csp14c02 job 4161130 load 93.64 89.95 89.34 | julia fcec20aeef (wt/rec-julia) TraitWorld 4dedaf4 experiments fe332bb6+dirty vanilla 45b6d15e34 | mbuilds | 11:48:43 all done (88 s) | 11:49:04 all done (107 s) | 11:49:40 all done (143 s) | 11:51:28 all done (253 s) | 11:58:39 all done (684 s) | 12:00:51 all done (816 s) | 12:02:13 all done (898 s) | 12:04:23 all done (1028 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   118 known; rows: 366 of 484 pass; 118 expected failures of a deviation row (exit 0) (684 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 283 passed, 2 failed, 0 skipped (long) (816 s)
KNOWN(309)                   lib      1 known; files: 28 passed, 1 failed of 29 (88 s)
KNOWN(E-373)                 suites   2 known; tde (TDE ee63f2c): exit 0 |TraitDifferentialEquations tests passed (143 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (107 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (253 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14603 codes, 0 sites (0 disjoint, 0 wider), 89 tested, 46 optional (exit 0) (898 s)
KNOWN(299, 308, T-207, T-208, T-248) record   782 known; NOT READ (code of a package image: 59331 invokes); cases 34; (a) I1 below 353, I1 settled 348, code instances 2851370, dynamic calls 65124, invokes whose target's code is not kept 59331, named 64030, operation (compiler §2.7: no fault) 746, other direction: dynamic where the code dispatches nothing 16100, read 281694, records whose code is not kept 50845, targets whose code is not kept 11480, the oracle's own code (not read) 5573, with a record 372891; (b) reader 4: both 324793, checks 987, record 381268, record-only 56475, verifier 324874, verifier-only 81; record only by class: package: in a frame the build has 691, package: past a row the record leaves to dispatch (open issue 286) 55673, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 88 (1028 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 118 known; 684 s; logs `implementation/oracle-runs/ode/corpus*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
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

## gates: KNOWN(289, 670)

- 2 known; 816 s; logs `implementation/oracle-runs/ode/gates*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
- gates in force and stage gates: 283 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 88 s; logs `implementation/oracle-runs/ode/lib*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
- files: 28 passed, 1 failed of 29
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 143 s; logs `implementation/oracle-runs/ode/suites*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
- tde (TDE ee63f2c): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 107 s; logs `implementation/oracle-runs/ode/mbuilds*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 253 s; logs `implementation/oracle-runs/ode/base*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 898 s; logs `implementation/oracle-runs/ode/scan*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
- corpus: phiscan: 14603 codes, 0 sites (0 disjoint, 0 wider), 89 tested, 46 optional (exit 0)
- table: phiscan: 5649 codes, 0 sites (0 disjoint, 0 wider), 48 tested, 39 optional (exit 0)
- report: phiscan: 9726 codes, 0 sites (0 disjoint, 0 wider), 54 tested, 40 optional (exit 0)
- plot: phiscan: 6841 codes, 0 sites (0 disjoint, 0 wider), 43 tested, 37 optional (exit 0)
- ode: phiscan: 11803 codes, 2 sites (0 disjoint, 2 wider), 78 tested, 38 optional (exit 0)
- lib: phiscan: 3432 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 49 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 782 known; 1028 s; logs `implementation/oracle-runs/ode/record*`
- heads of this verdict: julia fcec20aeef TraitWorld 4dedaf4 experiments fe332bb6+dirty
- **Not read:** NOT READ (code of a package image: 59331 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 353, I1 settled 348, code instances 2851370, dynamic calls 65124, invokes whose target's code is not kept 59331, named 64030, operation (compiler §2.7: no fault) 746, other direction: dynamic where the code dispatches nothing 16100, read 281694, records whose code is not kept 50845, targets whose code is not kept 11480, the oracle's own code (not read) 5573, with a record 372891; (b) reader 4: both 324793, checks 987, record 381268, record-only 56475, verifier 324874, verifier-only 81; record only by class: package: in a frame the build has 691, package: past a row the record leaves to dispatch (open issue 286) 55673, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 88
- app-ode: exit 0 26 s; a: 13170 read, 8 in I1; b: 0 in I1
- app-plot: exit 0 13 s; a: 11741 read, 10 in I1; b: 0 in I1
- app-report: exit 0 18 s; a: 13373 read, 10 in I1; b: 0 in I1
- app-table: exit 0 14 s; a: 8630 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 10 s; a: 7010 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 10 s; a: 7573 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 11 s; a: 7678 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 884 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1056 read, 21 in I1; b: 0 in I1
- corpus: exit 0 1027 s; a: 39594 read, 112 in I1; b: 81 in I1
- cprows: exit 0 16 s; a: 8651 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1500 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 11 s; a: 7303 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 646 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 782 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 782 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 11 s; a: 7089 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 10 s; a: 7276 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 12 s; a: 7603 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 12 s; a: 7709 read, 33 in I1; b: 0 in I1
- fc1-p13: exit 0 8 s; a: 6480 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 11 s; a: 7618 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 12 s; a: 7600 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1816 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 12 s; a: 7309 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 71 s; a: 17469 read, 30 in I1; b: 0 in I1
- fc1-p7: exit 0 13 s; a: 8247 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 10 s; a: 7184 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 7203 read, 13 in I1; b: 0 in I1
- odecore: exit 0 130 s; a: 27852 read, 59 in I1; b: 0 in I1
- sessionprogs: exit 0 12 s; a: 7334 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 37 s; a: 13674 read, 5 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 885 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 973 read, 30 in I1; b: 0 in I1
- Known, 299 (218): `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOContext{IOStream}, ::UnitRange{Int64}) | $(Expr(:invoke, MethodI`; `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOStream, ::UnitRange{Int64}) | $(Expr(:invoke, MethodInstance for`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte` …
- Known, 308 (482): `a app-ode below TraitWorld._empty_program_check pc 13: a generic call of convert | $(Expr(:invoke, CodeInstance for MethodInstance for Compiler.closed_errors!(:`; `a app-ode below TraitWorld._empty_program_check pc 13: a generic call of convert | $(Expr(:invoke, CodeInstance for MethodInstance for Compiler.closed_errors!(:`; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (77): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at multidimensional.jl:531 in MethodInstance for Base.IteratorsMD._splitrest(::Tuple{Vararg{Bool}}, ::Tuple{Bool}) pc 7: the` …
- Exceptions that matched nothing (stale?): T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`

