# Oracles: disc2-next

Heads: julia b56b254372 (julia-next) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34

Run: # oracles disc2-next 2026-12-19T18:08:00+01:00 csp14c01 job 4084792 load 14.79 14.59 14.13 | julia b56b254372 (julia-next) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34 | record | 18:08:12 all done (12 s)

```
KNOWN(299, 308)              record   97 known; cases 4; (a) I1 below 56, I1 settled 41, code instances 295443, dynamic calls 3973, invokes whose target's code is not kept 3458, named 3843, operation (compiler §2.7: no fault) 89, other direction: dynamic where the code dispatches nothing 565, read 6763, records whose code is not kept 120, targets whose code is not kept 418, the oracle's own code (not read) 694, with a record 6931; (b) reader 4: both 0, checks 4, record 0, record-only 0, verifier 0, verifier-only 0; record only by class:  (12 s)
```

## record: KNOWN(299, 308)

- 97 known; 12 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/disc2-next/record*`
- cases 4; (a) I1 below 56, I1 settled 41, code instances 295443, dynamic calls 3973, invokes whose target's code is not kept 3458, named 3843, operation (compiler §2.7: no fault) 89, other direction: dynamic where the code dispatches nothing 565, read 6763, records whose code is not kept 120, targets whose code is not kept 418, the oracle's own code (not read) 694, with a record 6931; (b) reader 4: both 0, checks 4, record 0, record-only 0, verifier 0, verifier-only 0; record only by class:
- f294-p1b: exit 0 8 s; a: 1508 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 10 s; a: 2351 read, 31 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 780 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2124 read, 7 in I1; b: 0 in I1
- Known, 299 (11): `a f294-p1b settled Base.show_unquoted pc 1494: an invoke of an instance with no code (::typeof(Base.show_list), ::IOContext{IOStream}, ::Vector{Any}, ::Char, ::`; `a f294-p1b settled Base.show_unquoted pc 1516: an invoke of an instance with no code (::typeof(Base.show_list), ::IOContext{IOStream}, ::Vector{Any}, ::Char, ::`; `a f294-p1b settled Base.show_unquoted pc 1810: an invoke of an instance with no code (::typeof(Base.show_list), ::IOContext{IOStream}, ::Vector{Any}, ::Char, ::` …
- Known, 308 (86): `a f294-p1b settled Base.invoke_interp_compiler pc 35: a generic call of typename (::typeof(Core.typename), ::Union{Type{Compiler.AbstractInterpreter}, Type{Comp`; `a f294-p1b settled Base.invoke_interp_compiler pc 57: a generic call of typename (::typeof(Core.typename), ::Union{Type{Compiler.AbstractInterpreter}, Type{Comp`; `a f294-p1b settled Base.invoke_interp_compiler pc 35: a generic call of typename (::typeof(Core.typename), ::Union{Type{Compiler.AbstractInterpreter}, Type{Comp` …
- Exceptions that matched nothing (stale?): 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ settled Base\.datatype_pointerfree pc 8: invoke \(`; 308 `^a fc1-p5 settled Main\.MR_PU9\.samekey pc [0-9]+: a generic call of (hash|isequal|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a c192-q2 settled Main\.call1 pc 2: a call of an unknown function \(Callable\{Tuple\{Float64\}, Float64\}\) .*\| rows 2:callable/`

