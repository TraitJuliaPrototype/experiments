# Oracles: ends

Heads: julia f62ad2edb9 (wt/ends-julia) TraitWorld 1a8859d experiments eebb18bc+dirty vanilla 45b6d15e34

Run: 14+01:00 csp14c07 job 4161120 load 6.65 1.41 1.14 | julia f62ad2edb9 (wt/ends-julia) TraitWorld 1a8859d experiments eebb18bc+dirty vanilla 45b6d15e34 | gates | # oracles ends 2026-12-25T11:45:14+01:00 csp14c07 job 4161119 load 6.65 1.41 1.14 | julia f62ad2edb9 (wt/ends-julia) TraitWorld 1a8859d experiments eebb18bc+dirty vanilla 45b6d15e34 | base | 11:46:53 all done (101 s) | 11:48:08 all done (176 s) | 11:48:56 all done (224 s) | 11:49:33 all done (259 s) | 11:52:29 all done (437 s) | 11:54:25 all done (551 s) | 11:57:02 all done (710 s) | 11:59:01 all done (827 s) | 12:00:44 all done (930 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   118 known; rows: 366 of 484 pass; 118 expected failures of a deviation row (exit 0) (710 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 282 passed, 2 failed, 0 skipped (long) (551 s)
KNOWN(309)                   lib      1 known; files: 28 passed, 1 failed of 29 (100 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 3618806): exit 0 |TraitDifferentialEquations tests passed (436 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (175 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (259 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14601 codes, 0 sites (0 disjoint, 0 wider), 89 tested, 46 optional (exit 0) (930 s)
KNOWN(299, 308, T-207, T-208, T-248) record   790 known; NOT READ (code of a package image: 59303 invokes); cases 34; (a) I1 below 348, I1 settled 361, code instances 2850750, dynamic calls 64358, invokes whose target's code is not kept 59303, named 63241, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 16101, read 280526, records whose code is not kept 50718, targets whose code is not kept 11497, the oracle's own code (not read) 5582, with a record 371613; (b) reader 4: both 325296, checks 1003, record 383414, record-only 58118, verifier 325377, verifier-only 81; record only by class: package: in a frame the build has 680, package: past a row the record leaves to dispatch (open issue 286) 57326, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 89 (827 s)
PASS                         sagc     12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0) (224 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 118 known; 710 s; logs `implementation/oracle-runs/ends/corpus*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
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

- 2 known; 551 s; logs `implementation/oracle-runs/ends/gates*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- gates in force and stage gates: 282 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 100 s; logs `implementation/oracle-runs/ends/lib*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- files: 28 passed, 1 failed of 29
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 436 s; logs `implementation/oracle-runs/ends/suites*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- tde (TDE 3618806): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 175 s; logs `implementation/oracle-runs/ends/mbuilds*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 259 s; logs `implementation/oracle-runs/ends/base*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 930 s; logs `implementation/oracle-runs/ends/scan*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- corpus: phiscan: 14601 codes, 0 sites (0 disjoint, 0 wider), 89 tested, 46 optional (exit 0)
- table: phiscan: 5647 codes, 0 sites (0 disjoint, 0 wider), 48 tested, 39 optional (exit 0)
- report: phiscan: 9724 codes, 0 sites (0 disjoint, 0 wider), 54 tested, 40 optional (exit 0)
- plot: phiscan: 6839 codes, 0 sites (0 disjoint, 0 wider), 43 tested, 37 optional (exit 0)
- ode: phiscan: 12219 codes, 2 sites (0 disjoint, 2 wider), 77 tested, 39 optional (exit 0)
- lib: phiscan: 3430 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 49 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 790 known; 827 s; logs `implementation/oracle-runs/ends/record*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- **Not read:** NOT READ (code of a package image: 59303 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 348, I1 settled 361, code instances 2850750, dynamic calls 64358, invokes whose target's code is not kept 59303, named 63241, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 16101, read 280526, records whose code is not kept 50718, targets whose code is not kept 11497, the oracle's own code (not read) 5582, with a record 371613; (b) reader 4: both 325296, checks 1003, record 383414, record-only 58118, verifier 325377, verifier-only 81; record only by class: package: in a frame the build has 680, package: past a row the record leaves to dispatch (open issue 286) 57326, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 89
- app-ode: exit 0 45 s; a: 13264 read, 8 in I1; b: 0 in I1
- app-plot: exit 0 34 s; a: 11759 read, 10 in I1; b: 0 in I1
- app-report: exit 0 57 s; a: 13435 read, 10 in I1; b: 0 in I1
- app-table: exit 0 24 s; a: 8694 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 9 s; a: 7010 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 9 s; a: 7575 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 11 s; a: 7686 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 890 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1058 read, 21 in I1; b: 0 in I1
- corpus: exit 0 826 s; a: 39252 read, 108 in I1; b: 81 in I1
- cprows: exit 0 36 s; a: 8713 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1505 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 7310 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 642 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 774 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 774 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 9 s; a: 7101 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 7288 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 12 s; a: 7615 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 12 s; a: 7712 read, 33 in I1; b: 0 in I1
- fc1-p13: exit 0 8 s; a: 6492 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 11 s; a: 7626 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 11 s; a: 7612 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1815 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 10 s; a: 7320 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 61 s; a: 17472 read, 30 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 8257 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 7197 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 7212 read, 13 in I1; b: 0 in I1
- odecore: exit 0 111 s; a: 26504 read, 71 in I1; b: 0 in I1
- sessionprogs: exit 0 31 s; a: 7362 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 34 s; a: 13736 read, 5 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 888 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 976 read, 30 in I1; b: 0 in I1
- Known, 299 (230): `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOStrea`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre` …
- Known, 308 (478): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode below TraitWorld.#_build_sites#170 pc 152: a generic call of convert | $(Expr(:invoke, CodeInstance for MethodInstance for Compiler.closed_errors!(::C` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (77): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at multidimensional.jl:531 in MethodInstance for Base.IteratorsMD._splitrest(::Tuple{Vararg{Bool}}, ::Tuple{Bool}) pc 7: the` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`

## sagc: PASS

- no failing item; 224 s; logs `implementation/oracle-runs/ends/sagc*`
- heads of this verdict: julia f62ad2edb9 TraitWorld 1a8859d experiments eebb18bc+dirty
- 12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0)

