# Oracles: keep

Heads: julia 711aa2ec6f (wt/keep-julia) TraitWorld 56ea5ba experiments 40b72d37+dirty vanilla 45b6d15e34

Run: 21 15.43 | julia 711aa2ec6f (wt/keep-julia) TraitWorld 56ea5ba experiments 40b72d37+dirty vanilla 45b6d15e34 | sagc | 08:52:43 all done (223 s) | # oracles keep 2026-12-25T08:52:49+01:00 csp14c10 job 4160703 load 28.81 27.29 18.24 | julia 711aa2ec6f (wt/keep-julia) TraitWorld 56ea5ba experiments 40b72d37+dirty vanilla 45b6d15e34 | suites | 09:00:08 all done (439 s) | # oracles keep 2026-12-25T09:00:13+01:00 csp14c10 job 4160719 load 4.88 9.22 12.81 | julia 711aa2ec6f (wt/keep-julia) TraitWorld 56ea5ba experiments 40b72d37+dirty vanilla 45b6d15e34 | base scan record | 09:28:32 all done (1699 s)

```
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (252 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14696 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (912 s)
KNOWN(299, 308, T-207, T-208, T-248) record   785 known; NOT READ (code of a package image: 30316 invokes); cases 34; (a) I1 below 343, I1 settled 361, code instances 2871033, dynamic calls 60587, invokes whose target's code is not kept 30316, named 59470, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 11054, read 112791, records whose code is not kept 1579, targets whose code is not kept 3726, the oracle's own code (not read) 5608, with a record 115481; (b) reader 4: both 325280, checks 997, record 383398, record-only 58118, verifier 325361, verifier-only 81; record only by class: package: in a frame the build has 680, package: past a row the record leaves to dispatch (open issue 286) 57326, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 89 (787 s)
```

## base: KNOWN(304)

- 2 known; 252 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/base*`
- heads of this verdict: julia 711aa2ec6f TraitWorld 56ea5ba experiments 40b72d37+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 912 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/scan*`
- heads of this verdict: julia 711aa2ec6f TraitWorld 56ea5ba experiments 40b72d37+dirty
- corpus: phiscan: 14696 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5741 codes, 0 sites (0 disjoint, 0 wider), 61 tested, 48 optional (exit 0)
- report: phiscan: 9803 codes, 0 sites (0 disjoint, 0 wider), 67 tested, 49 optional (exit 0)
- plot: phiscan: 6910 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 12266 codes, 2 sites (0 disjoint, 2 wider), 90 tested, 48 optional (exit 0)
- lib: phiscan: 3523 codes, 0 sites (0 disjoint, 0 wider), 93 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 785 known; 787 s; logs `/p/projects/coen/julia-trait-bound/wt/keep-root/experiments/implementation/oracle-runs/keep/record*`
- heads of this verdict: julia 711aa2ec6f TraitWorld 56ea5ba experiments 40b72d37+dirty
- **Not read:** NOT READ (code of a package image: 30316 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 343, I1 settled 361, code instances 2871033, dynamic calls 60587, invokes whose target's code is not kept 30316, named 59470, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 11054, read 112791, records whose code is not kept 1579, targets whose code is not kept 3726, the oracle's own code (not read) 5608, with a record 115481; (b) reader 4: both 325280, checks 997, record 383398, record-only 58118, verifier 325361, verifier-only 81; record only by class: package: in a frame the build has 680, package: past a row the record leaves to dispatch (open issue 286) 57326, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 89
- app-ode: exit 0 9 s; a: 1737 read, 3 in I1; b: 0 in I1
- app-plot: exit 0 5 s; a: 1109 read, 10 in I1; b: 0 in I1
- app-report: exit 0 7 s; a: 1267 read, 10 in I1; b: 0 in I1
- app-table: exit 0 6 s; a: 1291 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1101 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 5 s; a: 1725 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 7 s; a: 1818 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 872 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1075 read, 21 in I1; b: 0 in I1
- corpus: exit 0 786 s; a: 33189 read, 108 in I1; b: 81 in I1
- cprows: exit 0 11 s; a: 2792 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1519 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 6 s; a: 1438 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 2 s; a: 628 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 764 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 764 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 4 s; a: 1227 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 5 s; a: 1395 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 7 s; a: 1735 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 7 s; a: 1858 read, 33 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 587 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 6 s; a: 1594 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 6 s; a: 1732 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1801 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 6 s; a: 1474 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11600 read, 30 in I1; b: 0 in I1
- fc1-p7: exit 0 8 s; a: 2387 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 5 s; a: 1317 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 5 s; a: 1321 read, 13 in I1; b: 0 in I1
- odecore: exit 0 98 s; a: 19587 read, 71 in I1; b: 0 in I1
- sessionprogs: exit 0 5 s; a: 1465 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 23 s; a: 6723 read, 5 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 906 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 993 read, 30 in I1; b: 0 in I1
- Known, 299 (230): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte` …
- Known, 308 (473): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (77): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at multidimensional.jl:531 in MethodInstance for Base.IteratorsMD._splitrest(::Tuple{Vararg{Bool}}, ::Tuple{Bool}) pc 7: the` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`

