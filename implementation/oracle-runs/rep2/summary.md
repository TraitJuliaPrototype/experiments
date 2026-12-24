# Oracles: rep2

Heads: julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments f0946282 vanilla 45b6d15e34

Run: 3.31 71.05 59.43 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments f0946282 vanilla 45b6d15e34 | mbuilds | # oracles rep2 2026-12-24T11:33:45+01:00 csp14c17 job 4153089 load 64.49 56.82 40.46 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments f0946282 vanilla 45b6d15e34 | gates | # oracles rep2 2026-12-24T11:33:45+01:00 csp14c12 job 4153088 load 63.62 59.08 58.21 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments f0946282 vanilla 45b6d15e34 | suites base scan record | 11:36:23 all done (159 s) | 11:38:19 all done (274 s) | 11:49:06 all done (921 s)

```
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (434 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (274 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 13606 codes, 0 sites (0 disjoint, 0 wider), 90 tested, 35 optional (exit 0) (537 s)
KNOWN(299, 308, T-207, T-208, T-248) record   760 known; NOT READ (code of a package image: 30076 invokes); cases 34; (a) I1 below 338, I1 settled 357, code instances 2715964, dynamic calls 59502, invokes whose target's code is not kept 30076, named 58389, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 10918, read 110117, records whose code is not kept 1504, targets whose code is not kept 3696, the oracle's own code (not read) 5579, with a record 112256; (b) reader 4: both 59268, checks 898, record 74065, record-only 14797, verifier 59333, verifier-only 65; record only by class: package: in a frame the build has 199, package: past a row the record leaves to dispatch (open issue 286) 14519, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72 (384 s)
```

## suites: KNOWN(E-373)

- 2 known; 434 s; logs `/p/projects/coen/julia-trait-bound/wt/rep-root/wt/rep-exp/implementation/oracle-runs/rep2/suites*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 2c0ffdd experiments f0946282
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## base: KNOWN(304)

- 2 known; 274 s; logs `/p/projects/coen/julia-trait-bound/wt/rep-root/wt/rep-exp/implementation/oracle-runs/rep2/base*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 2c0ffdd experiments f0946282
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 537 s; logs `/p/projects/coen/julia-trait-bound/wt/rep-root/wt/rep-exp/implementation/oracle-runs/rep2/scan*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 2c0ffdd experiments f0946282
- corpus: phiscan: 13606 codes, 0 sites (0 disjoint, 0 wider), 90 tested, 35 optional (exit 0)
- table: phiscan: 5128 codes, 0 sites (0 disjoint, 0 wider), 33 tested, 26 optional (exit 0)
- report: phiscan: 9139 codes, 0 sites (0 disjoint, 0 wider), 39 tested, 27 optional (exit 0)
- plot: phiscan: 6294 codes, 0 sites (0 disjoint, 0 wider), 35 tested, 25 optional (exit 0)
- ode: phiscan: 11668 codes, 2 sites (0 disjoint, 2 wider), 69 tested, 27 optional (exit 0)
- lib: phiscan: 2905 codes, 0 sites (0 disjoint, 0 wider), 74 tested, 38 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`
- Exceptions that matched nothing (stale?): 301 `^scan (table|report): check \| disjoint \| MethodInstance for readtable\(::String, ::UInt8, ::Vector\{CSVColumn\}\) \| stmt [0-9]+ CSVCore\.jl:131 \|`

## record: KNOWN(299, 308, T-207, T-208, T-248)

- 760 known; 384 s; logs `/p/projects/coen/julia-trait-bound/wt/rep-root/wt/rep-exp/implementation/oracle-runs/rep2/record*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 2c0ffdd experiments f0946282
- **Not read:** NOT READ (code of a package image: 30076 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 338, I1 settled 357, code instances 2715964, dynamic calls 59502, invokes whose target's code is not kept 30076, named 58389, operation (compiler §2.7: no fault) 756, other direction: dynamic where the code dispatches nothing 10918, read 110117, records whose code is not kept 1504, targets whose code is not kept 3696, the oracle's own code (not read) 5579, with a record 112256; (b) reader 4: both 59268, checks 898, record 74065, record-only 14797, verifier 59333, verifier-only 65; record only by class: package: in a frame the build has 199, package: past a row the record leaves to dispatch (open issue 286) 14519, program: in a frame the build has 7, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 10 s; a: 1703 read, 3 in I1; b: 0 in I1
- app-plot: exit 0 6 s; a: 1141 read, 10 in I1; b: 0 in I1
- app-report: exit 0 8 s; a: 1436 read, 10 in I1; b: 0 in I1
- app-table: exit 0 6 s; a: 1456 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1141 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1742 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 7 s; a: 1816 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 896 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1074 read, 21 in I1; b: 0 in I1
- corpus: exit 0 384 s; a: 31023 read, 100 in I1; b: 65 in I1
- cprows: exit 0 12 s; a: 2873 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1516 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 6 s; a: 1462 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 641 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 5 s; a: 1240 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 6 s; a: 1444 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 8 s; a: 1720 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 8 s; a: 1856 read, 33 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 587 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 5 s; a: 1469 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 7 s; a: 1717 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1805 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 7 s; a: 1496 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11372 read, 29 in I1; b: 0 in I1
- fc1-p7: exit 0 9 s; a: 2413 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 5 s; a: 1349 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 5 s; a: 1363 read, 13 in I1; b: 0 in I1
- odecore: exit 0 121 s; a: 19142 read, 71 in I1; b: 0 in I1
- sessionprogs: exit 0 6 s; a: 1402 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 24 s; a: 6381 read, 5 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 903 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 996 read, 30 in I1; b: 0 in I1
- Known, 299 (230): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC` …
- Known, 308 (464): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …
- Known, T-208 (1): `a corpus below Main.E7_A3.e7a3 pc 20: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Core.kwcall(::@NamedTuple{init::Int6`
- Known, T-248 (61): `b corpus package unresolved ? at string:7 in MethodInstance for (::Main.N_CB9.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's re`; `b corpus package unresolved ? at string:6 in MethodInstance for (::Main.N_CB10.var"#g##0#g##1"{TraitWorld.Opaque{1}})() pc 3: the frame is not in the record's r`; `b corpus package unresolved argtail at subarray.jl:162 in MethodInstance for Base.rm_singleton_indices(::Tuple{Vararg{Bool}}, ::StepRange{Int64, Int64}) pc 11: ` …

