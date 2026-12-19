# Oracles: rec2-next

Heads: julia b56b254372 (julia-next) TraitWorld 929d206 experiments 045b5c9c+dirty vanilla 45b6d15e34

Run: # oracles rec2-next 2026-12-19T17:12:59+01:00 csp14c01 job 4082776 load 16.33 16.15 14.35 | julia b56b254372 (julia-next) TraitWorld 929d206 experiments 045b5c9c+dirty vanilla 45b6d15e34 | record | 17:17:33 all done (274 s)

```
FAIL                         record   1 unexpected; cases 35; (a) I1 below 360, I1 settled 382, code instances 2733811, dynamic calls 69893, invokes whose target's code is not kept 33753, named 68789, operation (compiler §2.7: no fault) 722, other direction: dynamic where the code dispatches nothing 9997, read 112271, records whose code is not kept 1301, targets whose code is not kept 4262, the oracle's own code (not read) 1931, with a record 114133; (b) reader 4: both 1236, checks 467, record 5724, record-only 4488, verifier 1237, verifier-only 1; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 8, program: past a row the record leaves to dispatch (open issue 286) 88 (274 s)
```

## record: FAIL

- 1 unexpected; 274 s; logs `rec2-next/record*`
- cases 35; (a) I1 below 360, I1 settled 382, code instances 2733811, dynamic calls 69893, invokes whose target's code is not kept 33753, named 68789, operation (compiler §2.7: no fault) 722, other direction: dynamic where the code dispatches nothing 9997, read 112271, records whose code is not kept 1301, targets whose code is not kept 4262, the oracle's own code (not read) 1931, with a record 114133; (b) reader 4: both 1236, checks 467, record 5724, record-only 4488, verifier 1237, verifier-only 1; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 8, program: past a row the record leaves to dispatch (open issue 286) 88
- app-ode: exit 0 19 s; a: 3106 read, 60 in I1; b: 0 in I1
- app-plot: exit 0 8 s; a: 1958 read, 8 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2318 read, 8 in I1; b: 0 in I1
- app-table: exit 0 8 s; a: 2363 read, 5 in I1; b: 0 in I1
- c192-q1: exit 0 6 s; a: 1257 read, 17 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1905 read, 18 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2582 read, 16 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 917 read, 13 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1092 read, 20 in I1; b: 0 in I1
- corpus: exit 0 127 s; a: 12210 read, 22 in I1; b: 0 in I1
- cprows: exit 0 13 s; a: 3977 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 9 s; a: 1540 read, 47 in I1; b: 0 in I1
- f294-p2: exit 0 8 s; a: 2363 read, 29 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 644 read, 0 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 806 read, 8 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 806 read, 8 in I1; b: 0 in I1
- f294-p7: exit 0 6 s; a: 2131 read, 5 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2464 read, 11 in I1; b: 0 in I1
- fc1-p10: exit 0 8 s; a: 2414 read, 5 in I1; b: 0 in I1
- fc1-p11: exit 0 16 s; a: 2941 read, 80 in I1; b: 1 in I1
- fc1-p12: exit 0 8 s; a: 2487 read, 37 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 644 read, 5 in I1; b: 0 in I1
- fc1-p15: exit 0 9 s; a: 2346 read, 13 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2411 read, 5 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1826 read, 2 in I1; b: 0 in I1
- fc1-p4: exit 0 8 s; a: 2328 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 49 s; a: 12040 read, 41 in I1; b: 0 in I1
- fc1-p7: exit 0 10 s; a: 3419 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2335 read, 12 in I1; b: 0 in I1
- fc1-p9: exit 0 9 s; a: 2329 read, 11 in I1; b: 0 in I1
- odecore: exit 0 96 s; a: 19423 read, 75 in I1; b: 0 in I1
- sessionprogs: exit 0 8 s; a: 2463 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 21 s; a: 6494 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 7 s; a: 919 read, 31 in I1; b: 0 in I1
- w195a-p309: exit 0 6 s; a: 1013 read, 30 in I1; b: 0 in I1
- **Unexpected (1):**
  - `b fc1-p11 program disjoint _declared_disjoint at n116_declared_results_named.jl:33 in MethodInstance for Main.Semi116.main(::Vector{String}) pc 18: the frame's record calls the call settled | a member's method returns outside the declared result: 'write(::Main.Semi116.S, ::UInt8)' returns String, outside Int64, the declared result of 'write(::IO, ::UInt8)::Int64' (a closed build refuses it`
- Known, 299 (303): `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (439): `a app-plot settled Base.Experimental.register_error_hint pc 13: a generic call of typename (::typeof(Core.typename), ::Type) | (Core.typename)(_3) | rows 13:fac`; `a app-plot below Base.Experimental.register_error_hint pc 14: a generic call of convert | $(Expr(:invoke, CodeInstance for MethodInstance for get!(::Type{Vector`; `a app-plot below Base.Experimental.register_error_hint pc 14: a generic call of convert | $(Expr(:invoke, CodeInstance for MethodInstance for get!(::Type{Vector` …

