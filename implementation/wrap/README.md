# wrap (E-1023): a type is under its own wrapper, whatever met the wrapper's bounds

**The question.** `struct W{P, X<:Marked}`, with `M` a member of `Marked` by `@implement`. `W{Int,M}` exists only because the membership met the wrapper's bound. The joins and the compiler's records ask the declared types only (stage `tjoin`), and there `W{Int,M} <: W` was "no" (finding 1228). So two `ODEProblem`s in one vector made a `Vector{Any}`.

**The baseline.** v1.13.2 for plain types. For trait code: the same struct with a declared member, `struct D <: Marked`.

**What would change the design:** code that is stale because "under its wrapper" is answered without an edge, or plain types answered otherwise than in v1.13.2.

**Base of the comparison:** julia `next` f8d7124bbc, TraitWorld eee5c84. **Built:** julia `wrap` @HEAD@, the same TraitWorld. Before `tjoin`: a7867d742d. v1.13.2 is 45b6d15e34. Machine: PIK compute nodes, shared.

## The rule

- **A bound that a wrapper itself puts on its parameter is given.** It was asked when the type was made. `<:` does not ask it again, in any world. So `W{Int,M} <: W`, by the declared types too.
- **A tighter bound is asked** as any other. `V{Int,M} <: (V{P,X} where {P, X<:Marked})`, with `V` unbounded, holds by the membership and not by the declared types.
- **Given at one place only.** In `Tuple{W{Int,X}, X} where X<:Marked` the second `X` is asked, in either order.
- **What is built from types that exist asks no membership:** the join of two types, and a type with another name for a variable.
- **Plain bounds are asked as in v1.13.2.** The rule acts only where an open set is involved.

**Its place.** `equal_var` in `src/subtype.c`, where a variable of the wrapper takes the value of an invariant parameter (`made_bound`, `meets_by_making`). The meet has the same question at one place (`intersect_var_`), and the fast path one more (`obvious_subtype`). `typejoin` and `tmerge` apply the wrapper through `jl_apply_type_given`. @LINES@

## The rule at each shape

Every row is in a gate, with `M` against `D`.

| Shape | Answer | Gate |
|---|---|---|
| Partial application, `W{Int,M} <: (W{Int,X} where X<:Marked)` | given | n420 |
| A looser bound than the wrapper's, `W{P,X} where {P<:Integer, X}` | given | n420 |
| A supertype with the same bound, `C1{M} <: AW`, two levels up too | given: the supertype is a type made from its own wrapper | n420 |
| Nested, `Vector{W{Int,M}} <: Vector{<:W}`, `Tuple{W}`, `Type{<:W}` | given | n420 |
| A bound that names another parameter, `Nest{X<:Marked, Y<:AbstractVector{X}}`, `Dep{A, X<:A}` | given, at the parameters the type has | n420 |
| A lower bound, `Low{X>:M}` | given | n420 |
| A variable at a second place, `Tuple{W{Int,X}, X}` | asked there, in both orders | n420 |
| Another set, or `All{Marked,Other}` | asked | n420 |
| `delete_membership` after `W{Int,M}` exists | the relation, `isa`, meets, joins, dispatch and compiled code do not change. Writing `W{Int,M}` raises. What asks the membership (`v(u)`, `M() isa Marked`) changes | n422, n424 |
| Images, in four orders of loading and in strict mode | the same answers, from the image's code and from code compiled in the session | n423 |

On the base, `isa` and `<:` contradicted each other after the membership was taken back (`logs/asks-base.log`).

## Results

@RESULTS@

## Who else asks the declared relation

`probes/uses.jl` has a row per use, `M` against `D`. On the base 18 of 38 rows differ; on the stage none (`logs/uses-{base,wrap}.log`).

| The use | Did the fault reach it? |
|---|---|
| `jltypes.c`: normal forms of unions (`Union{W{Int,M}, W}`), also inside a parameter, and their order | yes, 3 rows |
| `subtype.c`: normal form of `All{W{Int}, W{Int,M}}` | yes |
| `promotion.jl`: `typejoin`, `promote_typejoin`; so array literals, `map`, `vcat`, `Dict` | yes, 7 rows |
| `typelimits.jl`: `tmerge` of a type with the wrapper | yes |
| `typelimits.jl`: `tmerge` of unions and of tuples, the tuple's tail, `limit_type_size` | no |
| `abstractlattice.jl`: `covers`, `is_lattice_equal` | yes |
| `typelattice.jl`: `schanged` | yes |
| `tfuncs.jl`: `apply_type`, the folds of `isa` and `<:`; `typesubtract` | no: they ask the present memberships, with an edge |
| A method's signature `f(::W)`; `W{P,X} where …` against `W` by `jl_types_equal`; `morespecific` | no |
| `gf.c`, `get_intersect_visitor`: does a signature replace the other | yes |
| `gf.c`, `invalidate_mt_cache` and `could_lower_mt_cache` | yes: code was ended for nothing |
| `gf.c`, the other five (`check_interferences_covers` at two limits, `check_fully_ambiguous`, the matches, `member_union_holds`) | no |
| Edges: of `f(w)` and of `x isa W` | no stale answer. On the stage `x isa W` needs no edge, since no membership decides it |

## Three faults found on the way, repaired here

- **A join could raise after a membership was taken back.** `typejoin` wrote `W{P,M} where P` anew, which asks the bound. The base hid it: it answered `Any`. Now the join applies the wrapper without asking (n424).
- **Joins that hold a member were never folded by inference.** The compiler counts the memberships that an evaluation at compile time asks, and a fold that asked one is dropped. The count rose for questions whose answer no membership decides. Two askers were at fault: the join's own application, and a fast path that tried the wrapper, which for a wrapper with variables can never say yes. `lit(t) = [W(1,t), W(1.0,t)]` was inferred `Any`; now `Vector{W{P,M} where P}` (n421).
- **Renaming a variable asked memberships.** In an older world this was an internal error of inference (`probes/random.jl`, seed 21, on an earlier state of the stage). Now it asks none.

## What is not met as the brief words it

**"`main` is fully typed with no dispatched call."** The build is fully typed, and the element type is not `Any`. But the check also lists calls that a build resolves and a session dispatches: 10 in `two-models.jl`, 13 in `two-models-p.jl`, 23 in `two-models-typed.jl` (`logs/models-wrap.log`).
- They are not this fault. Before `tjoin` the lists are 10, 13 and 22 (`logs/models-before.log`).
- One `ODEProblem` alone is inferred `Any` in a session, on all three builds.
- What `tjoin` broke was `two-models-p.jl`, two problems with different parameters: the base refuses its `main` for 2 calls, the stage accepts it.

## Choices made here ("mine")

- **Given in every world, not only by the declared types.** Otherwise `isa` and `<:` would part after `delete_membership`, as they did.
- **Writing `W{Int,M}` after the membership is taken back still raises,** also when the type exists already. The rule is about types that exist, not about making one.
- **A variable is asked at every other place.** So no answer depends on the order of a walk.
- **Joins and renamings ask nothing.** They build from types whose bounds were met.
- **Gate n126 has a program of its own.** It needed a compiled method at `Base.Equatable` and found one by accident in Base's code, which inference now compiles otherwise. What it checks is unchanged, and it passes on the base too.
- **Two words of the fast path are off for wrappers with variables** (`obvious_subtype`). The test there could never say yes, in v1.13.2 neither, and it asked memberships.

## Left open

- **A stored normal form is not recognised as given.** `Val(s)` with `s = Tuple{W{Int,M},X} where X<:Marked` raises after the membership is taken back, or in an older world, while inference takes it as not raising. The base has it too.
- **Image seed 25 of `late` crashes** in three orders of loading. It stands in `tjoin`'s logs, on its build and on its base.

## Next

Nothing. The stage is handed in.

## Files

| File | What it does |
|---|---|
| `common.sh` | the trees and the arms (`before`, `base`, `plain`, `wrap`) |
| `probes/bound.jl` | the finding's probe |
| `probes/asks.jl`, `asks.sh` | every question about `W{Int,M}`, before and after `delete_membership` |
| `probes/uses.jl`, `uses.sh` | who asks the declared relation |
| `probes/random.jl`, `rand.sh` | random types and questions against a declared model, with memberships taken back |
| `probes/pairs.jl`, `pairs.sh` | `typejoin` of Base's types against v1.13.2 |
| `named_gates.sh` | gates by name, on an arm |
| `of_tjoin.sh` | the scripts of `tjoin` on this stage's arms; logs in `logs/tjoin/` |
| `models.sh` | `ux2`'s programs with two models in one array |
| `../gates/n420_*.jl` to `n424_*.jl` | the gates |
| `../oracle-runs/wrap/` | the nine oracles |
