# Oracles: chk4

Heads: julia 308e704cce (wt/chk4-julia) TraitWorld 22cef41 experiments 973a6b13+dirty vanilla 45b6d15e34

Run: # oracles chk4 2026-12-24T17:51:52+01:00 csp14c03 job 4157438 load 95.38 97.59 97.93 | julia 308e704cce (wt/chk4-julia) TraitWorld 22cef41 experiments 973a6b13+dirty vanilla 45b6d15e34 | corpus scan record sagc | # oracles chk4 2026-12-24T17:51:53+01:00 csp14c02 job 4157437 load 42.34 43.18 45.31 | julia 308e704cce (wt/chk4-julia) TraitWorld 22cef41 experiments 973a6b13+dirty vanilla 45b6d15e34 | gates lib suites mbuilds base | 18:00:37 all done (524 s) | 18:25:43 all done (2031 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   119 known; rows: 365 of 484 pass; 119 expected failures of a deviation row (exit 0) (728 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 263 passed, 2 failed, 0 skipped (long) (372 s)
KNOWN(309)                   lib      1 known; files: 28 passed, 1 failed of 29 (104 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (370 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (154 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (288 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 13999 codes, 0 sites (0 disjoint, 0 wider), 92 tested, 42 optional (exit 0) (1184 s)
KNOWN(299, 308, T-207, T-208, T-248) record   771 known; NOT READ (code of a package image: 31365 invokes); cases 34; (a) I1 below 330, I1 settled 360, code instances 2807086, dynamic calls 59490, invokes whose target's code is not kept 31365, named 58374, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 11429, read 123414, records whose code is not kept 5121, targets whose code is not kept 4228, the oracle's own code (not read) 5601, with a record 132022; (b) reader 4: both 326414, checks 998, record 385154, record-only 58740, verifier 326495, verifier-only 81; record only by class: package: in a frame the build has 885, package: past a row the record leaves to dispatch (open issue 286) 57757, program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 79 (847 s)
PASS                         sagc     12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0) (231 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 119 known; 728 s; logs `implementation/oracle-runs/chk4/corpus*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- rows: 365 of 484 pass; 119 expected failures of a deviation row (exit 0)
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
- Known, T-247 (64): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …

## gates: KNOWN(289, 670)

- 2 known; 372 s; logs `implementation/oracle-runs/chk4/gates*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- gates in force and stage gates: 263 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 104 s; logs `implementation/oracle-runs/chk4/lib*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- files: 28 passed, 1 failed of 29
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 370 s; logs `implementation/oracle-runs/chk4/suites*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 154 s; logs `implementation/oracle-runs/chk4/mbuilds*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 288 s; logs `implementation/oracle-runs/chk4/base*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 1184 s; logs `implementation/oracle-runs/chk4/scan*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- corpus: phiscan: 13999 codes, 0 sites (0 disjoint, 0 wider), 92 tested, 42 optional (exit 0)
- table: phiscan: 5727 codes, 0 sites (0 disjoint, 0 wider), 45 tested, 34 optional (exit 0)
- report: phiscan: 9793 codes, 0 sites (0 disjoint, 0 wider), 51 tested, 35 optional (exit 0)
- plot: phiscan: 6689 codes, 0 sites (0 disjoint, 0 wider), 36 tested, 32 optional (exit 0)
- ode: phiscan: 11016 codes, 2 sites (0 disjoint, 2 wider), 70 tested, 33 optional (exit 0)
- lib: phiscan: 3237 codes, 0 sites (0 disjoint, 0 wider), 79 tested, 45 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 771 known; 847 s; logs `implementation/oracle-runs/chk4/record*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- **Not read:** NOT READ (code of a package image: 31365 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 330, I1 settled 360, code instances 2807086, dynamic calls 59490, invokes whose target's code is not kept 31365, named 58374, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 11429, read 123414, records whose code is not kept 5121, targets whose code is not kept 4228, the oracle's own code (not read) 5601, with a record 132022; (b) reader 4: both 326414, checks 998, record 385154, record-only 58740, verifier 326495, verifier-only 81; record only by class: package: in a frame the build has 885, package: past a row the record leaves to dispatch (open issue 286) 57757, program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 79
- app-ode: exit 0 10 s; a: 1674 read, 4 in I1; b: 0 in I1
- app-plot: exit 0 6 s; a: 1144 read, 10 in I1; b: 0 in I1
- app-report: exit 0 8 s; a: 1355 read, 10 in I1; b: 0 in I1
- app-table: exit 0 6 s; a: 1372 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1114 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1717 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 7 s; a: 1785 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 885 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1056 read, 21 in I1; b: 0 in I1
- corpus: exit 0 847 s; a: 33069 read, 94 in I1; b: 81 in I1
- cprows: exit 0 12 s; a: 2732 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1500 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 6 s; a: 1440 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 639 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 772 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 772 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 5 s; a: 1248 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 5 s; a: 1416 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 8 s; a: 1717 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 8 s; a: 1819 read, 33 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 592 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 5 s; a: 1448 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 7 s; a: 1714 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1806 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 7 s; a: 1470 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 53 s; a: 10684 read, 29 in I1; b: 0 in I1
- fc1-p7: exit 0 8 s; a: 2361 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 6 s; a: 1339 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 5 s; a: 1339 read, 13 in I1; b: 0 in I1
- odecore: exit 0 138 s; a: 25539 read, 71 in I1; b: 0 in I1
- sessionprogs: exit 0 6 s; a: 1481 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 53 s; a: 12560 read, 5 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 882 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 973 read, 30 in I1; b: 0 in I1
- Known, 299 (230): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOContext{IOStream}, ::UnitRange{Int64}) | $(Expr(:invoke, MethodI` …
- Known, 308 (459): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode below Compiler.closed_errors! pc 14: a generic call of convert | $(Expr(:invoke, CodeInstance for MethodInstance for Pair{Any, Vector{Any}}(::Any, ::A` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (77): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at subarray.jl:162 in MethodInstance for Base.rm_singleton_indices(::Tuple{Vararg{Bool}}, ::StepRange{Int64, Int64}) pc 11: ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`

## sagc: PASS

- no failing item; 231 s; logs `implementation/oracle-runs/chk4/sagc*`
- heads of this verdict: julia 308e704cce TraitWorld 22cef41 experiments 973a6b13+dirty
- 12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0)

