# Oracles: disc2-f294b

Heads: julia 5ea522da68 (wt/f294-julia-b) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34

Run: # oracles disc2-f294b 2026-12-19T18:07:48+01:00 csp14c01 job 4084792 load 15.39 14.69 14.16 | julia 5ea522da68 (wt/f294-julia-b) TraitWorld 929d206 experiments 71c198e1+dirty vanilla 45b6d15e34 | record | 18:07:59 all done (11 s)

```
FAIL                         record   6 unexpected; cases 4; (a) I1 below 1, I1 settled 5, code instances 294306, dynamic calls 10, named 5, other direction: dynamic where the code dispatches nothing 1, read 25, targets whose code is not kept 0, with a record 25; (b) reader 4: both 0, checks 4, record 0, record-only 0, verifier 0, verifier-only 0; record only by class:  (11 s)
```

## record: FAIL

- 6 unexpected; 11 s; logs `/p/projects/coen/julia-trait-bound/wt/w195a-exp/implementation/w195a/runs/disc2-f294b/record*`
- cases 4; (a) I1 below 1, I1 settled 5, code instances 294306, dynamic calls 10, named 5, other direction: dynamic where the code dispatches nothing 1, read 25, targets whose code is not kept 0, with a record 25; (b) reader 4: both 0, checks 4, record 0, record-only 0, verifier 0, verifier-only 0; record only by class:
- f294-p1b: exit 0 6 s; a: 23 read, 5 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 0 read, 0 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 2 read, 1 in I1; b: 0 in I1
- f294-p7: exit 0 7 s; a: 0 read, 0 in I1; b: 0 in I1
- **Unexpected (6):**
  - `a f294-p1b settled Main.ft_S2c pc 5: a generic call of c2 (::typeof(Main.P.c2), ::Integer) | (Main.P.c2)(%18) | rows 5:fact/111/0 | - | MethodInstance for ft_S2c(::Vector{Integer})`
  - `a f294-p1b settled Main.ft_S2 pc 5: a generic call of a2 (::typeof(Main.P.a2), ::Any) | (Main.P.a2)(%18) | rows 5:fact/11/0 | - | MethodInstance for ft_S2(::Vector{Any})`
  - `a f294-p1b settled Main.ft_C1 pc 5: a generic call of cp1 (::typeof(Main.P.cp1), ::Any, ::Int64) | (Main.P.cp1)(%18, 1) | rows 5:fact/11/0 | - | MethodInstance for ft_C1(::Vector{Any})`
  - `a f294-p1b settled Main.ft_C3 pc 5: a generic call of ct (::typeof(Main.P.ct), ::Any, ::Int64) | (Main.P.ct)(%18, 1) | rows 5:fact/11/0 | - | MethodInstance for ft_C3(::Vector{Any})`
  - `a f294-p1b settled Main.ft_S2n pc 5: a generic call of a3 (::typeof(Main.P.a3), ::Any) | (Main.P.a3)(%18) | rows 5:fact/11/0 | - | MethodInstance for ft_S2n(::Vector{Any})`
  - `a f294-p6b below Main.ftc pc 4: a generic call of leaf | $(Expr(:invoke, CodeInstance for MethodInstance for Main.Q.cb(::Int64, ::Vector{Integer}), :(Main.Q.cb), :(%4), Core.Argument(3))) | rows 4:fact/101/0 | the invoked code is a row's target: false; its method has @nospecialize: false; its bits nortsite true nodyncall false; inlined from MethodInstance for Main.Q.ca(::Int64, ::Vector{Integer});`
- Exceptions that matched nothing (stale?): 299 `^a \S+ (settled|below) \S+ pc [0-9]+: an invoke of an instance with no code`; 308 `^a \S+ below \S+ pc [0-9]+: .*\| the invoked code is a row's target: false; its method has @nospecialize: true;`; 308 `^a \S+ settled \S+ pc [0-9]+: a generic call of typename \(::typeof\(Core\.typename\), ::(Type|Union\{Type\{[^|]*\})\) \|`; 308 `^a \S+ settled \S+ pc [0-9]+: a generic call of firstindex \(::typeof\(firstindex\), ::AbstractString\) \| .*\| rows [0-9]+:constant/`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ settled Base\.datatype_pointerfree pc 8: invoke \(`; 308 `^a fc1-p5 settled Main\.MR_PU9\.samekey pc [0-9]+: a generic call of (hash|isequal|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a c192-q2 settled Main\.call1 pc 2: a call of an unknown function \(Callable\{Tuple\{Float64\}, Float64\}\) .*\| rows 2:callable/`

