# E-976, surf: what the typed surface of Base has to hold

What packages on the way from a CSV file to a binary use of Base that the surface `TraitBase` (traits §10.5) does not hold, and where Base's answer is wide although the code is typed. It feeds [the surface's design](../../../writeup/plans/2026-12-24-typed-surface.md). Builds: julia 62d9fc68ef, v1.13.2, TraitWorld 2c0ffdd (the path) and 68f0c7b (comp), the ports at stage sch.

## 1. The uses

`uses.sh` (a compute node, a minute) counts names of Base, Core and the standard libraries outside the surface, a use being a name at a line, in 14 modules: the path's four packages and their trait modules, and comp's six. `logs/uses-path.tsv`, `logs/uses-comp.tsv`.

863 uses of 123 names. By family:

| Family | Uses | The most used |
|---|---|---|
| Making and filling arrays | 156 | `collect`, comprehensions (`Generator`), array literals (`vect`), `copy`, `append!`, `zeros` |
| Predicates | 139 | `isempty`, `>`, `>=`, `!=`, `in` |
| Ranges and positions | 136 | `a:b`, `eachindex`, `lastindex` |
| Tuples and pairs | 135 | destructuring, `first`, `last`, keyword arguments (`NamedTuple`, `merge`, `pairs`), `zip`, `enumerate` |
| Text | 104 | `string` and interpolation (69, in all 14), `join`, `rpad` |
| Functions that take a function | 61 | `map`, `any`, `sum`, `sort`, `findfirst`, `maximum` |
| Rounding and remainders | 30 | `round`, `floor`, `mod1`, `evalpoly` |
| Others | 102 | broadcast, `size`, `fieldnames`, `tryparse` |

A count of names says how often code meets the edge of the surface, not that the code fails its check: a call at concrete types is settled by its inference.

## 2. A function handed to a function (findings 739, 733, 759)

`map(v -> sum(center(v)), vs)`, where `center` calls `map` with a closure that captures a value, is a `Vector` without an element type. Not a missing declaration: Julia's inference takes the inner `map` for a recursion of the outer one. The inner closure's type is larger than the outer's, so the call is widened to force convergence (`abstract_call_method`'s limit).

- **Which functions** (`nested-hof.jl`, 23 of Base's): wide are `map`, `foldl`, `mapfoldl`, `accumulate`, `findall`, and broadcast. The other 17 are typed. The same in v1.13.2 and on `next` (`logs/nested-hof-*.log`).
- **The answer depends on what was inferred before.** If the inner call's result is in the cache, nothing is limited. So the verdict of fully typed code does too (`order.jl`, `logs/order-*.log`):

| Before `fully_typed(total)` in a fresh session | Verdict |
|---|---|
| nothing | not fully typed |
| `fully_typed(center)` | fully typed |
| a call of `center`, or its inference by plain code | not fully typed |

- **Julia has a hook for it,** `Method.recursion_relation`: with one at `map` and `collect_similar` that allows the call, the result is `Vector{Float64}` (`relation.jl`). A relation that looks only at the arguments that are functions repairs nothing (`nested-hof.jl relation`), since `collect_similar` gets the function inside a `Generator`.

## 3. What prints in a build (finding 762)

`print.jl` asks `fully_typed` for 22 types, by `println`, by interpolation and at the `show` of the prompt (`logs/print.log`; julia 38e69505a4, TraitWorld cb300b1; a compute node, three minutes). Numbers, symbols, ranges, structs and unions with `missing` or `nothing` pass. Arrays, dictionaries and sets fail in each way; pairs, tuples and named tuples by `println`. The first cause each report names is one of: a property of an `IOContext` read as `Any`, a `Pair` whose type is made from its values, a call in the latest world, `inferencebarrier`. The rule that follows: [the surface, §4](../../../writeup/plans/2026-12-24-typed-surface.md).
