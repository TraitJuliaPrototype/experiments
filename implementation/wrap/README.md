# wrap (E-1023): a type is under its own wrapper, whatever met the wrapper's bounds

**The question.** `struct W{P, X<:Marked}`, with `M` a member of `Marked` by `@implement`. `W{Int,M}` exists only because the membership met the wrapper's bound. The joins and the compiler's records ask the declared types only (stage `tjoin`), and there `W{Int,M} <: W` was "no" (finding 1228). So two `ODEProblem`s in one vector made a `Vector{Any}`.

**The baseline.** v1.13.2 for plain types. For trait code: the same struct with a declared member, `struct D <: Marked`.

**What would change the design:** code that is stale because "under its wrapper" is answered without an edge, or plain types answered otherwise than in v1.13.2.

**Base of the comparison:** julia `next` f8d7124bbc, TraitWorld eee5c84. **Built:** julia `wrap` ad32c3a416 (four commits; the numbers below are of 0e4d142833, the third, but for "The laws" and the oracles), the same TraitWorld. Before `tjoin`: a7867d742d. v1.13.2 is 45b6d15e34. Machine: PIK compute nodes, shared.

## The rule

- **A bound that a wrapper itself puts on its parameter is given.** It was asked when the type was made. `<:` does not ask it again, in any world. So `W{Int,M} <: W`, by the declared types too.
- **A tighter bound is asked** as any other. `V{Int,M} <: (V{P,X} where {P, X<:Marked})`, with `V` unbounded, holds by the membership and not by the declared types.
- **Given at one place only.** In `Tuple{W{Int,X}, X} where X<:Marked` the second `X` is asked, in either order.
- **Given only where the question leaves every variable as it is.** In `W{<:T,T} where T` the bound names an open variable, which would take the wrapper's bound for its value. There the parameter is asked, as before the stage.
- **What is built from types that exist asks no membership:** the join of two types, and a type with another name for a variable.
- **Plain bounds are asked as in v1.13.2.** The rule acts only where an open set is involved.

**Its place.** `equal_var` in `src/subtype.c`, where a variable of the wrapper takes the value of an invariant parameter (`made_bound`, `meets_by_making`). The meet has the same question at one place (`intersect_var_`), and the fast path one more (`obvious_subtype`). `typejoin` and `tmerge` apply the wrapper through `jl_apply_type_given`. In all 204 lines added and 15 removed; 169 of the changed lines are in `src/subtype.c`.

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

| Condition of the brief | Result | Log |
|---|---|---|
| `bound.jl`: `W`, `C1`/`AW` as with `D`; `V` unchanged | **Met.** All 11 shapes | `logs/bound-{base,wrap}.log` |
| `ux2`'s programs: the element type is not `Any` | **Met.** `ODEProblem{Float64, P, …} where P` | `logs/models-{before,base,wrap}.log` |
| The same: `main` fully typed, no dispatched call | **Fully typed: met. No dispatched call: not met as worded** (below) | the same |
| New gates, which fail on the base | **Met.** n420 to n424 pass in the product setting and under `--compile-by-facts=all`. The base fails all five in both | `logs/named-{base,wrap}-own{,-all}.log` |
| n405 to n409, n45, n41, n49, n297, `w155b/gate_d11` | **Met.** n241, n298, n336 too | `logs/named-wrap-tjoin.log` |
| The pairs of plain types of E-1017 | **Met.** 131,839 and 76,176 pairs, equal to v1.13.2's | `logs/tjoin/plain.log` |
| The pairs of `bound.jl` | **Met for the part that v1.13.2 can name.** `typejoin` of 190,969 pairs of 437 types of Base: none differs from v1.13.2. Of 13,417,569 pairs, 3 differ between the two ways to walk, on the base and on the stage | `logs/pairs.log`, `logs/bound-wrap.log` |
| v1.13.2's answer for the 3 `ReinterpretArray` pairs | `AbstractArray`. The base and the stage say so too; it is kept | `logs/pairs.log` |
| Inference no slower | **Met.** 3,900 methods in 21.21 s on the base and 21.09 s on the stage (medians) | `logs/tjoin/time.log` |
| Joins no slower | **Nearly.** Numeric types 61.2 ns and 64.9 ns, other types 147.4 ns and 148.8 ns, `==` 35.9 ns and 37.4 ns on numeric types, 40.6 ns and 42.0 ns on others (base, stage; medians of five rounds; the table below) | `logs/tjoin/time.log`, `logs/join-copies.log` |
| The random programs of `tjoin/random.sh` | **Met.** 0 stale answers. The counts of `tjoin`, line by line; in one run two image programs left no result ("Left open") | `logs/tjoin/random/`, `logs/late-again.log` |
| Random types against a declared model (new) | 48 seeds of 12 programs, 186,624 answers of compiled code, 0 wrong. The base has 39 to 58 wrong a seed | `logs/rand-{base,wrap}.log` |
| Julia's own tests | The same counts and the same failures as `tjoin` | `logs/tjoin/jltests-wrap.log` |
| The nine oracles | **Met: no failing item that `tjoin` does not have.** Gates 353 of 355 (n75, n130: known), corpus 479 of 484, lib 29 of 29; suites, base, scan, record: the known items only, the same; mbuilds and sagc pass. `record` read 423,056 calls (`tjoin`: 422,995) | `../oracle-runs/wrap/summary.md`, against `../oracle-runs/tjoin/`; again on ad32c3a416: `../oracle-runs/wrap2/`, the same failing items |

**The time of a join.** The copy of `typejoin` in the stage's image takes 3.5 ns more on numeric types. In the runtime such a pair takes the path it took before, with one test more at most.

| `typejoin`, pairs of 22 numeric types | Base | Stage |
|---|---|---|
| the copy in Julia's image | 61.8 to 62.1 ns | 64.8 to 64.9 ns |
| the base's source, compiled again in a session, four copies | 60.5 to 63.2 ns | 62.0 to 64.7 ns |
| the stage's source, the same way | | 62.1 to 62.9 ns |

So most of the difference is where the code lies, not what it does; about 1 ns is left.

## The laws

Before the merge the checker of stage `laws` ran on the base and on the stage, six seeds of 90 s (`logs/laws-{base,wrap}.log`). It found a fault that the oracles, the gates and `probes/random.jl` had passed:
- `W{Int,Int}() isa (W{<:T,T} where T)` was true on the base and false on the stage at 0e4d142833. The wrapper's bound was compared with the open `T`, which took it for its value. Repaired in ad32c3a416 (`binds_none`), with eight shapes in gate n420.

Then both builds were asked the same questions at 1,000 random worlds of types, memberships and removals, 15 million answers (`logs/laws-compare.log`):

| Question | yes to no | no to yes |
|---|---|---|
| `<:`, `isa`, a meet that is not empty, the declared relation; memberships in force | 0 | 2,313 (the declared relation, and 10 meets) |
| the same, after the memberships are taken back | 0 | 7,759 |
| a join that is above both types | 837 | 2,423 |

- **The 837 joins:** in the 30 looked at, one type has a variable that does not state the wrapper's bound, as `W{T,S} where T`. v1.13.2 gives the same join, `W`, and there too `<:` does not see that the type is under it. The base gave `Any` or a trait.
- **Three laws fail in new places** (finding 1273; L1.trans0, L2.under0, L2.above0), each beside an answer that was wrong and is right now: what a type gives by being made is not given further on (`W{Int} ≤ W ≤ A{<:X}`, not `W{Int} ≤ A{<:X}`), nor at another spelling of either side (`W{T} where Int<:T<:Int`; `W{<:T} where T<:X`, which equals `W`).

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
- **A test of the fast path is left out for wrappers with variables** (`obvious_subtype`). It asked whether the wrapper is under the other side. For such a wrapper it can never say yes, in v1.13.2 neither.

## Left open

- **A stored normal form is not recognised as given.** `Val(s)` with `s = Tuple{W{Int,M},X} where X<:Marked` raises after the membership is taken back, or in an older world, while inference takes it as not raising. The base has it too.
- **Image seed 25 of `late` crashes** in three orders of loading, on the base as well; it stands in `tjoin`'s logs too. A package image's code calls `W8(y1)` with `y1::All{X,Y}`, and `jl_subtype_env` gets an address that is no type. Not looked into.
- **One run of `late` counted two image programs fewer** than `tjoin`'s, one in each setting: a line with the result is missing, and no crash was reported. Ten more runs on the stage and five on the base gave the counts of `tjoin` (`logs/late-again.log`). The cause was not found.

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
| `probes/join_copies.jl`, `join_copies.sh` | the time of `typejoin`, compiled several times from one source |
| `named_gates.sh` | gates by name, on an arm |
| `of_tjoin.sh` | the scripts of `tjoin` on this stage's arms; logs in `logs/tjoin/` |
| `models.sh` | `ux2`'s programs with two models in one array |
| `../gates/n420_*.jl` to `n424_*.jl` | the gates |
| `../oracle-runs/wrap/` | the nine oracles |
