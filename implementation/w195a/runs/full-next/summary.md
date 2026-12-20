# Oracles: full-next

Heads: julia b56b254372 (julia-next) TraitWorld 929d206 experiments 045b5c9c vanilla 45b6d15e34

Run: # oracles full-next 2026-12-19T17:04:24+01:00 csp14c01 job 4082705 load 9.55 11.69 12.19 | julia b56b254372 (julia-next) TraitWorld 929d206 experiments 045b5c9c vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan record | 17:14:30 all done (606 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (94 s)
FAIL                         gates    3 unexpected; gates in force and stage gates: 155 passed, 4 failed, 0 skipped (long) (464 s)
FAIL                         lib      1 unexpected; files: 25 passed, 1 failed of 26 (86 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (298 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (228 s)
FAIL                         base     1 unexpected; subtype : exit 0 317568 43 317611 ; core : exit 0 7354041 7 7354048 ; ambiguous : exit 1 153 6 3 162 ; worlds : exit 0 161 161 ; Compiler/inline : exit 0 358 4 362 1m; Compiler/inference : exit 0 1846 10 1856 1m; detect_ambiguities(Base) : 4 ; (520 s)
KNOWN(301, E-615)            scan     4 known; corpus: phiscan: 3781 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 32 optional (exit 0) (218 s)
FAIL                         record   756 unexpected; cases 35; (a) I1 below 360, I1 settled 395, code instances 2733673, dynamic calls 71467, invokes whose target's code is not kept 36141, named 70225, operation (compiler §2.7: no fault) 847, other direction: dynamic where the code dispatches nothing 10212, read 114004, records whose code is not kept 1301, targets whose code is not kept 4760, with a record 115866; (b) reader 4: both 1236, checks 467, record 5724, record-only 4488, verifier 1237, verifier-only 1; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 8, program: past a row the record leaves to dispatch (open issue 286) 88 (194 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 94 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/corpus*`
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: FAIL

- 3 unexpected; 464 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/gates*`
- gates in force and stage gates: 155 passed, 4 failed, 0 skipped (long)
- **Unexpected (3):**
  - `FAIL n72_check_instances.jl (exit 1)`
  - `FAIL n74_programs_fully_typed.jl (exit 1)`
  - `FAIL n79_no_method_fails.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: FAIL

- 1 unexpected; 86 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/lib*`
- files: 25 passed, 1 failed of 26
- **Unexpected (1):**
  - `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 298 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/suites*`
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 228 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/mbuilds*`
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: FAIL

- 1 unexpected; 520 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/base*`
- subtype : exit 0 317568 43 317611 ; core : exit 0 7354041 7 7354048 ; ambiguous : exit 1 153 6 3 162 ; worlds : exit 0 161 161 ; Compiler/inline : exit 0 358 4 362 1m; Compiler/inference : exit 0 1846 10 1856 1m; detect_ambiguities(Base) : 4 ;
- **Unexpected (1):**
  - `base detect_ambiguities(Base): 4  against vanilla's 0  `
- Known, 304 (1): `base ambiguous: exit 1 | 153 6 3 162  against vanilla's exit 0 | 155 3 158  `
- Exceptions that matched nothing (stale?): 304 `^base detect_ambiguities\(Base\): 4 against vanilla's 0`

## scan: KNOWN(301, E-615)

- 4 known; 218 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/scan*`
- corpus: phiscan: 3781 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 32 optional (exit 0)
- table: phiscan: 4897 codes, 1 sites (1 disjoint, 0 wider), 15 tested, 20 optional (exit 0)
- report: phiscan: 8909 codes, 1 sites (1 disjoint, 0 wider), 21 tested, 21 optional (exit 0)
- plot: phiscan: 6120 codes, 0 sites (0 disjoint, 0 wider), 17 tested, 20 optional (exit 0)
- ode: phiscan: 11342 codes, 2 sites (0 disjoint, 2 wider), 51 tested, 22 optional (exit 0)
- lib: phiscan: 2734 codes, 0 sites (0 disjoint, 0 wider), 72 tested, 35 optional (exit 0)
- Known, 301 (2): `scan table: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitCS`; `scan report: check | disjoint | MethodInstance for readtable(::String, ::UInt8, ::Vector{CSVColumn}) | stmt 360 CSVCore.jl:131 | φ :: CSVColumn | value :(TraitC`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: FAIL

- 756 unexpected; 194 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/full-next/record*`
- cases 35; (a) I1 below 360, I1 settled 395, code instances 2733673, dynamic calls 71467, invokes whose target's code is not kept 36141, named 70225, operation (compiler §2.7: no fault) 847, other direction: dynamic where the code dispatches nothing 10212, read 114004, records whose code is not kept 1301, targets whose code is not kept 4760, with a record 115866; (b) reader 4: both 1236, checks 467, record 5724, record-only 4488, verifier 1237, verifier-only 1; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 8, program: past a row the record leaves to dispatch (open issue 286) 88
- app-ode: exit 0 20 s; a: 3152 read, 60 in I1; b: 0 in I1
- app-plot: exit 0 8 s; a: 2006 read, 8 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2366 read, 8 in I1; b: 0 in I1
- app-table: exit 0 8 s; a: 2411 read, 5 in I1; b: 0 in I1
- c192-q1: exit 0 7 s; a: 1307 read, 18 in I1; b: 0 in I1
- c192-q2: exit 0 7 s; a: 1954 read, 19 in I1; b: 0 in I1
- c192-q3: exit 0 8 s; a: 2633 read, 17 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 966 read, 13 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1143 read, 20 in I1; b: 0 in I1
- corpus: exit 0 127 s; a: 12247 read, 24 in I1; b: 0 in I1
- cprows: exit 0 14 s; a: 4022 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1591 read, 47 in I1; b: 0 in I1
- f294-p2: exit 0 8 s; a: 2413 read, 29 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 689 read, 0 in I1; b: 0 in I1
- f294-p6: exit 0 5 s; a: 853 read, 8 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 853 read, 8 in I1; b: 0 in I1
- f294-p7: exit 0 6 s; a: 2179 read, 5 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2512 read, 11 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2460 read, 5 in I1; b: 0 in I1
- fc1-p11: exit 0 16 s; a: 2989 read, 80 in I1; b: 1 in I1
- fc1-p12: exit 0 8 s; a: 2535 read, 37 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 690 read, 5 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2394 read, 13 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2459 read, 5 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1905 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 8 s; a: 2380 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 54 s; a: 12087 read, 43 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 3471 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 2383 read, 12 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2379 read, 11 in I1; b: 0 in I1
- odecore: exit 0 109 s; a: 19491 read, 77 in I1; b: 0 in I1
- sessionprogs: exit 0 8 s; a: 2508 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 21 s; a: 6542 read, 13 in I1; b: 0 in I1
- w195a-p308: exit 0 6 s; a: 970 read, 31 in I1; b: 0 in I1
- w195a-p309: exit 0 6 s; a: 1064 read, 30 in I1; b: 0 in I1
- **Unexpected (756):**
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Nothing, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Compiler.NativeInterpreter, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_s`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 514: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool, member_split::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Any, ::Any, ::Any, ::Any, ::Int64) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operat`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 257: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64, operation::Bool}, ::typeof(Compiler.abstract_call_gf_by_type), ::Any, ::Any, ::Compiler.ArgInfo, ::Any, ::Type, ::Any, ::Any) | $(Expr(:invoke, MethodInstance for Core.kwcall(::@NamedTuple{max_union_splitting::Int64, operation::Boo`
  - … 716 more in `record.fails`

