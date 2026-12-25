# Oracles: edge

Heads: julia 57fa4a5fbe (wt/edge-julia) TraitWorld 4e093c2 experiments f6026354 vanilla 45b6d15e34

Run: | julia 57fa4a5fbe (wt/edge-julia) TraitWorld 4e093c2 experiments f6026354 vanilla 45b6d15e34 | gates corpus | # oracles edge 2026-12-25T21:13:56+01:00 csp14c07 job 4163293 load 27.18 24.36 35.54 | julia 57fa4a5fbe (wt/edge-julia) TraitWorld 4e093c2 experiments f6026354 vanilla 45b6d15e34 | lib suites base | # oracles edge 2026-12-25T21:13:56+01:00 csp14c05 job 4163292 load 40.25 38.27 41.52 | julia 57fa4a5fbe (wt/edge-julia) TraitWorld 4e093c2 experiments f6026354 vanilla 45b6d15e34 | record scan sagc mbuilds | 21:21:06 all done (430 s) | 21:28:45 all done (889 s) | 21:41:05 all done (1629 s)

```
KNOWN(299, 308, 969, T-207, T-208, T-248) record   678 known; NOT READ (code of a package image: 30010 invokes); cases 34; (a) I1 below 268, I1 settled 326, code instances 2873279, dynamic calls 59711, invokes whose target's code is not kept 30010, named 58642, operation (compiler §2.7: no fault) 743, other direction: dynamic where the code dispatches nothing 10839, read 110788, records whose code is not kept 1252, targets whose code is not kept 3545, the oracle's own code (not read) 5506, with a record 112616; (b) reader 4: both 324787, checks 981, record 381258, record-only 56471, verifier 324871, verifier-only 84; record only by class: package: in a frame the build has 690, package: past a row the record leaves to dispatch (open issue 286) 55673, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 85 (781 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (848 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (261 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (181 s)
```

## record: KNOWN(299, 308, 969, T-207, T-208, T-248)

- 678 known; 781 s; logs `/p/projects/coen/julia-trait-bound/wt/edge-root/experiments/implementation/oracle-runs/edge/record*`
- heads of this verdict: julia 57fa4a5fbe TraitWorld 4e093c2 experiments f6026354
- **Not read:** NOT READ (code of a package image: 30010 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 268, I1 settled 326, code instances 2873279, dynamic calls 59711, invokes whose target's code is not kept 30010, named 58642, operation (compiler §2.7: no fault) 743, other direction: dynamic where the code dispatches nothing 10839, read 110788, records whose code is not kept 1252, targets whose code is not kept 3545, the oracle's own code (not read) 5506, with a record 112616; (b) reader 4: both 324787, checks 981, record 381258, record-only 56471, verifier 324871, verifier-only 84; record only by class: package: in a frame the build has 690, package: past a row the record leaves to dispatch (open issue 286) 55673, program: in a frame the build has 23, program: past a row the record leaves to dispatch (open issue 286) 85
- app-ode: exit 0 9 s; a: 1564 read, 3 in I1; b: 0 in I1
- app-plot: exit 0 5 s; a: 1056 read, 3 in I1; b: 0 in I1
- app-report: exit 0 7 s; a: 1215 read, 3 in I1; b: 0 in I1
- app-table: exit 0 5 s; a: 1238 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 4 s; a: 1089 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 5 s; a: 1712 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 6 s; a: 1803 read, 11 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 885 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1074 read, 21 in I1; b: 0 in I1
- corpus: exit 0 780 s; a: 33333 read, 104 in I1; b: 81 in I1
- cprows: exit 0 11 s; a: 2746 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1517 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 6 s; a: 1420 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 619 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 758 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 758 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 4 s; a: 1180 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 5 s; a: 1349 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 6 s; a: 1686 read, 3 in I1; b: 0 in I1
- fc1-p12: exit 0 7 s; a: 1835 read, 29 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 540 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 6 s; a: 1577 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 6 s; a: 1683 read, 3 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1787 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 6 s; a: 1455 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 59 s; a: 11574 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 8 s; a: 2371 read, 26 in I1; b: 0 in I1
- fc1-p8: exit 0 4 s; a: 1300 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 5 s; a: 1289 read, 9 in I1; b: 0 in I1
- odecore: exit 0 116 s; a: 19365 read, 59 in I1; b: 3 in I1
- sessionprogs: exit 0 6 s; a: 1413 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 19 s; a: 5694 read, 1 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 906 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 997 read, 30 in I1; b: 0 in I1
- Known, 299 (218): `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOStrea`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre` …
- Known, 308 (375): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, 969 (3): `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`; `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`; `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (77): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at subarray.jl:162 in MethodInstance for Base.rm_singleton_indices(::Tuple{Vararg{Bool}}, ::StepRange{Int64, Int64}) pc 11: ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`

## scan: KNOWN(E-615)

- 2 known; 848 s; logs `/p/projects/coen/julia-trait-bound/wt/edge-root/experiments/implementation/oracle-runs/edge/scan*`
- heads of this verdict: julia 57fa4a5fbe TraitWorld 4e093c2 experiments f6026354
- corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5730 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 9875 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7000 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11679 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3450 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## sagc: PASS

- no failing item; 261 s; logs `/p/projects/coen/julia-trait-bound/wt/edge-root/experiments/implementation/oracle-runs/edge/sagc*`
- heads of this verdict: julia 57fa4a5fbe TraitWorld 4e093c2 experiments f6026354
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

## mbuilds: PASS

- no failing item; 181 s; logs `/p/projects/coen/julia-trait-bound/wt/edge-root/experiments/implementation/oracle-runs/edge/mbuilds*`
- heads of this verdict: julia 57fa4a5fbe TraitWorld 4e093c2 experiments f6026354
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

