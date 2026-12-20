# Oracles: rr-restart

Heads: julia b56b254372 (julia-next) TraitWorld 929d206 experiments a4cbad1e vanilla 45b6d15e34

Run: # oracles rr-restart 2026-12-19T18:19:22+01:00 csp14c01 job 4086245 load 14.03 13.11 13.43 | julia b56b254372 (julia-next) TraitWorld 929d206 experiments a4cbad1e vanilla 45b6d15e34 | record | 18:20:21 all done (59 s)

```
KNOWN(299, 308)              record   201 known; cases 10; (a) I1 below 117, I1 settled 84, code instances 723600, dynamic calls 4541, invokes whose target's code is not kept 7482, named 4251, operation (compiler §2.7: no fault) 206, other direction: dynamic where the code dispatches nothing 831, read 11142, records whose code is not kept 300, targets whose code is not kept 854, the oracle's own code (not read) 1732, with a record 11562; (b) reader 4: both 4, checks 2, record 4, record-only 0, verifier 4, verifier-only 0; record only by class:  (58 s)
```

## record: KNOWN(299, 308)

- 201 known; 58 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-review-exp/implementation/w195a-review/logs/rr-restart/record*`
- cases 10; (a) I1 below 117, I1 settled 84, code instances 723600, dynamic calls 4541, invokes whose target's code is not kept 7482, named 4251, operation (compiler §2.7: no fault) 206, other direction: dynamic where the code dispatches nothing 831, read 11142, records whose code is not kept 300, targets whose code is not kept 854, the oracle's own code (not read) 1732, with a record 11562; (b) reader 4: both 4, checks 2, record 4, record-only 0, verifier 4, verifier-only 0; record only by class:
- c192-q1: exit 0 7 s; a: 1158 read, 16 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 889 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1062 read, 21 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1508 read, 48 in I1; b: 0 in I1
- f294-p5: exit 0 4 s; a: 640 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 780 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 780 read, 11 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2451 read, 13 in I1; b: 0 in I1
- w195a-p308: exit 0 7 s; a: 893 read, 32 in I1; b: 0 in I1
- w195a-p309: exit 0 6 s; a: 981 read, 30 in I1; b: 0 in I1
- Known, 299 (44): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOContext{IOStream}, ::UnitRange{Int64}) | $(Expr(:invoke, MethodI` …
- Known, 308 (157): `a c192-q1 settled Base.Experimental.register_error_hint pc 13: a generic call of typename (::typeof(Core.typename), ::Type) | (Core.typename)(_3) | rows 13:fact`; `a c192-q1 below Base.Experimental.register_error_hint pc 14: a generic call of convert | $(Expr(:invoke, CodeInstance for MethodInstance for get!(::Type{Vector{`; `a c192-q1 settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Exceptions that matched nothing (stale?): 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ settled Base\.datatype_pointerfree pc 8: invoke \(`; 308 `^a fc1-p5 settled Main\.MR_PU9\.samekey pc [0-9]+: a generic call of (hash|isequal|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a c192-q2 settled Main\.call1 pc 2: a call of an unknown function \(Callable\{Tuple\{Float64\}, Float64\}\) .*\| rows 2:callable/`

