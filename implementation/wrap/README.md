# wrap (E-1023): a type is under its own wrapper

**The question.** `struct W{P, X<:Marked}` with `M` a member of `Marked` by `@implement`: `W{Int,M}` exists only because the membership met the wrapper's bound. What the compiler records and the joins ask the declared types only (stage `tjoin`), and there `W{Int,M} <: W` was "no" (finding 1228).

**The baseline.** v1.13.2 for plain types; the same struct with a declared member `D <: Marked`.

**What would change the design:** code that is stale because "under its wrapper" is answered without an edge, or plain types answered otherwise than v1.13.2.

## The rule

- A bound that a wrapper itself puts on its parameter was asked when the type was made. It is *given*: `<:` does not ask it again, in any world.
- So `W{Int,M} <: W`, by the declared types too. A join keeps the wrapper.
- A tighter bound than the wrapper's own is asked as any other bound.
- A variable that a wrapper's parameter gave a value is asked at every other place it stands: `Tuple{W{Int,X}, X} where X<:Marked`.
- Given only where an open set is involved. Plain bounds are asked as in v1.13.2.

## Next

- The build of `wt/wrap-julia` (b6925689cb) runs; then `bound.jl`, `asks.sh`, `uses.sh`, the gates n420 to n423 and `rand.sh` on `A=wrap`.
- Then the conditions: `named_gates.sh`, `of_tjoin.sh` (plain, identity, time, random, jltests), `models.sh`, the nine oracles.

## Files

| File | What it does |
|---|---|
| `common.sh` | the trees and the arms |
| `probes/bound.jl` | the finding's probe |
| `probes/asks.jl`, `asks.sh` | every question about `W{Int,M}`, before and after `delete_membership` |
| `probes/uses.jl`, `uses.sh` | who asks the declared relation: a row per use, `M` against `D` |
| `probes/random.jl`, `rand.sh` | random types and questions, against a declared model |
| `named_gates.sh` | gates by name |
| `of_tjoin.sh` | the scripts of `tjoin` on this stage's arms |
| `models.sh` | `ux2`'s programs with two models in one array |
