# Oracles: keep

Heads: julia 580bb7066a (wt/keep-julia) TraitWorld 5df2936 experiments 19c16ad7+dirty vanilla 45b6d15e34

Run: lia) TraitWorld 56ea5ba experiments 40b72d37+dirty vanilla 45b6d15e34 | base scan record | 09:28:32 all done (1699 s) | # oracles keep 2026-12-25T14:00:19+01:00 csp14c03 job 4161562 load 91.76 94.79 97.23 | julia 580bb7066a (wt/keep-julia) TraitWorld 5df2936 experiments 19c16ad7 vanilla 45b6d15e34 | gates corpus lib mbuilds | 14:13:20 all done (781 s) | # oracles keep 2026-12-25T14:17:08+01:00 csp14c10 job 4161609 load 15.40 28.21 19.54 | julia 580bb7066a (wt/keep-julia) TraitWorld 5df2936 experiments 19c16ad7+dirty vanilla 45b6d15e34 | base scan record sagc suites | 14:44:40 all done (1652 s)

```
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (258 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14698 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (878 s)
KNOWN(299, 308, T-207, T-208, T-248) record   785 known; NOT READ (code of a package image: 30782 invokes); cases 34; (a) I1 below 343, I1 settled 361, code instances 2871839, dynamic calls 60515, invokes whose target's code is not kept 30782, named 59398, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 11041, read 112776, records whose code is not kept 1579, targets whose code is not kept 3701, the oracle's own code (not read) 5614, with a record 115466; (b) reader 4: both 325280, checks 997, record 383398, record-only 58118, verifier 325361, verifier-only 81; record only by class: package: in a frame the build has 680, package: past a row the record leaves to dispatch (open issue 286) 57326, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 89 (774 s)
PASS                         sagc     12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0) (228 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 3618806): exit 0 |TraitDifferentialEquations tests passed (425 s)
```

## base: KNOWN(304)

- 2 known; 258 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/base*`
- heads of this verdict: julia 580bb7066a TraitWorld 5df2936 experiments 19c16ad7+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 878 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/scan*`
- heads of this verdict: julia 580bb7066a TraitWorld 5df2936 experiments 19c16ad7+dirty
- corpus: phiscan: 14698 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5743 codes, 0 sites (0 disjoint, 0 wider), 61 tested, 48 optional (exit 0)
- report: phiscan: 9805 codes, 0 sites (0 disjoint, 0 wider), 67 tested, 49 optional (exit 0)
- plot: phiscan: 6912 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 12240 codes, 2 sites (0 disjoint, 2 wider), 90 tested, 48 optional (exit 0)
- lib: phiscan: 3525 codes, 0 sites (0 disjoint, 0 wider), 93 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 785 known; 774 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/record*`
- heads of this verdict: julia 580bb7066a TraitWorld 5df2936 experiments 19c16ad7+dirty
- **Not read:** NOT READ (code of a package image: 30782 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 343, I1 settled 361, code instances 2871839, dynamic calls 60515, invokes whose target's code is not kept 30782, named 59398, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 11041, read 112776, records whose code is not kept 1579, targets whose code is not kept 3701, the oracle's own code (not read) 5614, with a record 115466; (b) reader 4: both 325280, checks 997, record 383398, record-only 58118, verifier 325361, verifier-only 81; record only by class: package: in a frame the build has 680, package: past a row the record leaves to dispatch (open issue 286) 57326, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 89
- app-ode: exit 0 9 s; a: 1740 read, 3 in I1; b: 0 in I1
- app-plot: exit 0 5 s; a: 1105 read, 10 in I1; b: 0 in I1
- app-report: exit 0 6 s; a: 1260 read, 10 in I1; b: 0 in I1
- app-table: exit 0 5 s; a: 1285 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1107 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1722 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 7 s; a: 1818 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 882 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1057 read, 21 in I1; b: 0 in I1
- corpus: exit 0 772 s; a: 33275 read, 108 in I1; b: 81 in I1
- cprows: exit 0 10 s; a: 2780 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1503 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 5 s; a: 1427 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 640 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 774 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 774 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 4 s; a: 1223 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 5 s; a: 1393 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 7 s; a: 1734 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 7 s; a: 1849 read, 33 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 584 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 6 s; a: 1608 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 6 s; a: 1731 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1804 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 6 s; a: 1454 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11583 read, 30 in I1; b: 0 in I1
- fc1-p7: exit 0 8 s; a: 2375 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 4 s; a: 1324 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 5 s; a: 1321 read, 13 in I1; b: 0 in I1
- odecore: exit 0 97 s; a: 19610 read, 71 in I1; b: 0 in I1
- sessionprogs: exit 0 5 s; a: 1459 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 23 s; a: 6714 read, 5 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 885 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 976 read, 30 in I1; b: 0 in I1
- Known, 299 (230): `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOS`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte` …
- Known, 308 (473): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (77): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at multidimensional.jl:531 in MethodInstance for Base.IteratorsMD._splitrest(::Tuple{Vararg{Bool}}, ::Tuple{Bool}) pc 7: the` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`

## sagc: PASS

- no failing item; 228 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/sagc*`
- heads of this verdict: julia 580bb7066a TraitWorld 5df2936 experiments 19c16ad7+dirty
- 12 files against 89d9f2c4a3: checked: 12 files; findings: 0 (exit 0)

## suites: KNOWN(E-373)

- 2 known; 425 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/suites*`
- heads of this verdict: julia 580bb7066a TraitWorld 5df2936 experiments 19c16ad7+dirty
- tde (TDE 3618806): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

