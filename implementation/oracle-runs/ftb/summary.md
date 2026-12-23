# Oracles: ftb

Heads: julia 88aecd1552 (wt/ftb-julia2) TraitWorld 4788f98 experiments a24d9252 vanilla 45b6d15e34

Run: 1552 (wt/ftb-julia2) TraitWorld 4788f98 experiments a24d9252 vanilla 45b6d15e34 | corpus base | # oracles ftb 2026-12-23T21:13:03+01:00 csp14c25 job 4139840 load 62.26 68.24 65.30 | julia 88aecd1552 (wt/ftb-julia2) TraitWorld 4788f98 experiments a24d9252 vanilla 45b6d15e34 | lib suites mbuilds | # oracles ftb 2026-12-23T21:13:03+01:00 csp14c24 job 4139839 load 48.02 53.41 53.39 | julia 88aecd1552 (wt/ftb-julia2) TraitWorld 4788f98 experiments a24d9252 vanilla 45b6d15e34 | scan record | 21:17:19 all done (256 s) | 21:17:50 all done (287 s) | 21:19:58 all done (415 s) | 21:21:27 all done (504 s)

```
KNOWN(301, E-615)            scan     4 known; corpus: phiscan: 13221 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 34 optional (exit 0) (305 s)
KNOWN(299, 308, T-207, T-208, T-248) record   743 known; NOT READ (code of a package image: 30521 invokes); cases 34; (a) I1 below 318, I1 settled 374, code instances 2681010, dynamic calls 61218, invokes whose target's code is not kept 30521, named 60123, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9552, read 102714, records whose code is not kept 1527, targets whose code is not kept 3780, the oracle's own code (not read) 5607, with a record 104875; (b) reader 4: both 1357, checks 716, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72 (199 s)
```

## scan: KNOWN(301, E-615)

- 4 known; 305 s; logs `/p/projects/coen/julia-trait-bound/wt/ftb-root/experiments/implementation/oracle-runs/ftb/scan*`
- heads of this verdict: julia 88aecd1552 TraitWorld 4788f98 experiments a24d9252
- corpus: phiscan: 13221 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 34 optional (exit 0)
- table: phiscan: 5014 codes, 1 sites (1 disjoint, 0 wider), 29 tested, 24 optional (exit 0)
- report: phiscan: 9025 codes, 1 sites (1 disjoint, 0 wider), 35 tested, 25 optional (exit 0)
- plot: phiscan: 6236 codes, 0 sites (0 disjoint, 0 wider), 31 tested, 24 optional (exit 0)
- ode: phiscan: 11557 codes, 2 sites (0 disjoint, 2 wider), 65 tested, 26 optional (exit 0)
- lib: phiscan: 2877 codes, 0 sites (0 disjoint, 0 wider), 74 tested, 37 optional (exit 0)
- Known, 301 (2): `scan table: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitCS`; `scan report: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitC`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 743 known; 199 s; logs `/p/projects/coen/julia-trait-bound/wt/ftb-root/experiments/implementation/oracle-runs/ftb/record*`
- heads of this verdict: julia 88aecd1552 TraitWorld 4788f98 experiments a24d9252
- **Not read:** NOT READ (code of a package image: 30521 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 318, I1 settled 374, code instances 2681010, dynamic calls 61218, invokes whose target's code is not kept 30521, named 60123, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9552, read 102714, records whose code is not kept 1527, targets whose code is not kept 3780, the oracle's own code (not read) 5607, with a record 104875; (b) reader 4: both 1357, checks 716, record 5851, record-only 4494, verifier 1408, verifier-only 51; record only by class: package: in a frame the build has 23, package: past a row the record leaves to dispatch (open issue 286) 4392, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 17 s; a: 2513 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 8 s; a: 1440 read, 10 in I1; b: 0 in I1
- app-report: exit 0 8 s; a: 1793 read, 10 in I1; b: 0 in I1
- app-table: exit 0 7 s; a: 1812 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 6 s; a: 1182 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1792 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 7 s; a: 1875 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 893 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1069 read, 21 in I1; b: 0 in I1
- corpus: exit 0 154 s; a: 16856 read, 16 in I1; b: 51 in I1
- cprows: exit 0 12 s; a: 3234 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1515 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 7 s; a: 1760 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 644 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 785 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 785 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 6 s; a: 1542 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 6 s; a: 1867 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 9 s; a: 1791 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 1860 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 3 s; a: 632 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 7 s; a: 1745 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 8 s; a: 1788 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1798 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 8 s; a: 1727 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 58 s; a: 11368 read, 33 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 2817 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 1746 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 7 s; a: 1732 read, 13 in I1; b: 0 in I1
- odecore: exit 0 129 s; a: 19784 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 7 s; a: 1799 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 24 s; a: 6889 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 4 s; a: 893 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 988 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 603: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 259: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 603: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (463): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (47): `b corpus package unresolved getproperty at errorshow.jl:1052 in MethodInstance for (::Base.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_fra`; `b corpus package unresolved == at errorshow.jl:1146 in MethodInstance for Base._backtrace_collapse_repeated_locations!(::Vector{Any}) pc 170: the frame is not i`; `b corpus package unresolved == at errorshow.jl:997 in MethodInstance for Base.var"#show_backtrace#859"(::Nothing, ::typeof(Base.show_backtrace), ::IO, ::Vector{` …

