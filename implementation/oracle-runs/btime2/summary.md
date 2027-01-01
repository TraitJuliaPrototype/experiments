# Oracles: btime2

Heads: julia 4be04f48fe (wt/btime-julia) TraitWorld 1104f54 experiments 5e84fa15e vanilla 45b6d15e34

Run: # oracles btime2 2027-01-01T23:39:51+01:00 csp14c10 job 4244792 load 33.18 38.41 40.34 | julia 4be04f48fe (wt/btime-julia) TraitWorld 1104f54 experiments 5e84fa15e vanilla 45b6d15e34 | lib base corpus record scan | 23:54:57 all done (906 s)

```
PASS                         lib      files: 29 passed, 0 failed of 29 (68 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (242 s)
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (130 s)
KNOWN(1032, 1099, 299, 308)  record   484 known; NOT READ (code of a package image: 24883 invokes); cases 34; (a) I1 below 246, I1 settled 219, code instances 3117774, dynamic calls 68781, invokes whose target's code is not kept 24883, named 67850, operation (compiler §2.7: no fault) 712, other direction: dynamic where the code dispatches nothing 21249, read 78978, records whose code is not kept 1430, targets whose code is not kept 3333, the oracle's own code (not read) 5618, with a record 80830; (b) reader 4: both 59, checks 767, record 158, record-only 99, verifier 78, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80 (393 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11684 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0) (513 s)
```

## lib: PASS

- no failing item; 68 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime2/lib*`
- heads of this verdict: julia 4be04f48fe TraitWorld 1104f54 experiments 5e84fa15e
- files: 29 passed, 0 failed of 29

## base: KNOWN(304)

- 2 known; 242 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime2/base*`
- heads of this verdict: julia 4be04f48fe TraitWorld 1104f54 experiments 5e84fa15e
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 130 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime2/corpus*`
- heads of this verdict: julia 4be04f48fe TraitWorld 1104f54 experiments 5e84fa15e
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## record: KNOWN(1032, 1099, 299, 308)

- 484 known; 393 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime2/record*`
- heads of this verdict: julia 4be04f48fe TraitWorld 1104f54 experiments 5e84fa15e
- **Not read:** NOT READ (code of a package image: 24883 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 246, I1 settled 219, code instances 3117774, dynamic calls 68781, invokes whose target's code is not kept 24883, named 67850, operation (compiler §2.7: no fault) 712, other direction: dynamic where the code dispatches nothing 21249, read 78978, records whose code is not kept 1430, targets whose code is not kept 3333, the oracle's own code (not read) 5618, with a record 80830; (b) reader 4: both 59, checks 767, record 158, record-only 99, verifier 78, verifier-only 19; record only by class: program: in a frame the build has 19, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 9 s; a: 1665 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 5 s; a: 1343 read, 3 in I1; b: 0 in I1
- app-report: exit 0 7 s; a: 1647 read, 3 in I1; b: 0 in I1
- app-table: exit 0 5 s; a: 1496 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 4 s; a: 1064 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1767 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 7 s; a: 1732 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 879 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1055 read, 21 in I1; b: 0 in I1
- corpus: exit 0 393 s; a: 22413 read, 32 in I1; b: 0 in I1
- cprows: exit 0 7 s; a: 1968 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1494 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 5 s; a: 1483 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 639 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 4 s; a: 1283 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 5 s; a: 1459 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 8 s; a: 1763 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 7 s; a: 1864 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 4 s; a: 548 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 6 s; a: 1605 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 7 s; a: 1722 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 5 s; a: 1810 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 6 s; a: 1492 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 4 s; a: 473 read, 1 in I1; b: 0 in I1
- fc1-p7: exit 0 8 s; a: 2359 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 5 s; a: 1386 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 5 s; a: 1385 read, 9 in I1; b: 0 in I1
- odecore: exit 0 40 s; a: 8564 read, 2 in I1; b: 0 in I1
- sessionprogs: exit 0 6 s; a: 1531 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 14 s; a: 5698 read, 2 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 878 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 971 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`; `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`
- Known, 299 (106): `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOS`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre` …
- Known, 308 (357): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a fc1-p5 settled Main\.MR_PU9\.samekey pc [0-9]+: a generic call of (hash|isequal|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`

## scan: KNOWN(E-615)

- 2 known; 513 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime2/scan*`
- heads of this verdict: julia 4be04f48fe TraitWorld 1104f54 experiments 5e84fa15e
- corpus: phiscan: 11684 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0)
- table: phiscan: 7189 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 67 optional (exit 0)
- report: phiscan: 11388 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 68 optional (exit 0)
- plot: phiscan: 8195 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 65 optional (exit 0)
- ode: phiscan: 12758 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 65 optional (exit 0)
- lib: phiscan: 4750 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 77 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:351 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:351 | φ :: Type{<:Integer} | value :(%10) :: A`

