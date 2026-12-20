# Oracles: rr-restart

Heads: julia d5d6167518 (julia-next) TraitWorld 47e4f2b experiments a4cbad1e+dirty vanilla 45b6d15e34

Run: # oracles rr-restart 2026-12-20T12:01:31+01:00 csp14c01 job 4093575 load 8.06 7.93 9.89 | julia d5d6167518 (julia-next) TraitWorld 47e4f2b experiments a4cbad1e+dirty vanilla 45b6d15e34 | record | # oracles rr-restart 2026-12-20T12:02:56+01:00 csp14c01 job 4093578 load 7.06 7.66 9.62 | julia d5d6167518 (julia-next) TraitWorld 47e4f2b experiments a4cbad1e+dirty vanilla 45b6d15e34 | record | 12:05:58 all done (182 s)

```
KNOWN(299, 308)              record   222 known; NOT READ (code of a package image: 9391 invokes); cases 11; (a) I1 below 126, I1 settled 96, code instances 816782, dynamic calls 15118, invokes whose target's code is not kept 9391, named 14800, operation (compiler §2.7: no fault) 222, other direction: dynamic where the code dispatches nothing 1708, read 23312, records whose code is not kept 330, targets whose code is not kept 1065, the oracle's own code (not read) 1840, with a record 23774; (b) reader 4: both 59, checks 167, record 59, record-only 0, verifier 59, verifier-only 0; record only by class:  (182 s)
```

## record: KNOWN(299, 308)

- 222 known; 182 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/logs/rr-restart/record*`
- heads of this verdict: julia d5d6167518 TraitWorld 47e4f2b experiments a4cbad1e+dirty
- **Not read:** NOT READ (code of a package image: 9391 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 11; (a) I1 below 126, I1 settled 96, code instances 816782, dynamic calls 15118, invokes whose target's code is not kept 9391, named 14800, operation (compiler §2.7: no fault) 222, other direction: dynamic where the code dispatches nothing 1708, read 23312, records whose code is not kept 330, targets whose code is not kept 1065, the oracle's own code (not read) 1840, with a record 23774; (b) reader 4: both 59, checks 167, record 59, record-only 0, verifier 59, verifier-only 0; record only by class:
- c192-q1: exit 0 5 s; a: 1165 read, 16 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 894 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1072 read, 21 in I1; b: 0 in I1
- corpus: exit 0 132 s; a: 12120 read, 21 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1515 read, 48 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 639 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 782 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 782 read, 11 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2448 read, 13 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 902 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 993 read, 30 in I1; b: 0 in I1
- Known, 299 (45): `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOContext{IOStre`; `a c192-q1 below Base.show_type_name pc 112: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for print(::IOStream, ::Stri`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte` …
- Known, 308 (177): `a c192-q1 settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a c192-q1 settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a c192-q1 settled Base.Experimental.register_error_hint pc 13: a generic call of typename (::typeof(Core.typename), ::Type) | (Core.typename)(_3) | rows 13:fact` …
- Exceptions that matched nothing (stale?): 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ settled Base\.datatype_pointerfree pc 8: invoke \(`; 308 `^a fc1-p5 settled Main\.MR_PU9\.samekey pc [0-9]+: a generic call of (hash|isequal|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a c192-q2 settled Main\.call1 pc 2: a call of an unknown function \(Callable\{Tuple\{Float64\}, Float64\}\) .*\| rows 2:callable/`

