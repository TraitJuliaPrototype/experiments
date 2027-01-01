# rel (E-1032): which relation an operation asks, repaired at the rule

**The question.** Stage `laws` (E-1024) found operations that answer by the wrong relation, or whose answer no change of a membership ends. Which rule is behind each, and does a repair at the rule keep every right answer?

**The baseline.** v1.13.2 for plain code; the laws of [types as sets](../../../writeup/plans/2027-01-01-types-as-sets.md) for trait code.

**What would change the design:** a repair that costs right answers, or plain types answered otherwise than in v1.13.2.

**Base of the comparison:** julia `next` ad32c3a416, TraitWorld eee5c84. **Built:** julia `rel`, TraitWorld `rel`.

The two relations: `≤₀`, the declared types alone; `≤w`, with the memberships of the world w.

## The rules

| Finding | The operation asks | What it asked | Gate |
|---|---|---|---|
| 1247 | The meet of a tuple type x with a set X: whether a type under x is in X, by `≤w`. A tuple type is covariant, so the members may be of x's own name (`Tuple{Int}` under `Tuple{Any}`) | Whether x itself matches an entry's member | n440 |
| 1250 | `S isa t` for a type S, and the meet of a kind with t: `Type{S} ≤w t`, where t names a set, also inside `All{X,Y}` | For an intersection, nothing: the answer was no | n441 |
| 1253 | Code that folds a question about `Type{S}` records it, for the entry of `Type{S}` itself may come and go | Three places took an answer without a record (below) | n442 |
| 1256 | The declared relation asks `≤₀` at every step, also on the way up to `Box{X}` for `S <: Box{X}`. And a question about S names X | The step up asked `≤w`, since the walks saw no set in S | n443 |
| 1249 | `delete_membership(X, Y)` refuses a declared supertrait | The refusal compared expressions with types, and never fired | n444 |
| 1248 | A variable between X and X stands for X: in an invariant position it is compared by `≤₀`, as X is | Each bound by `≤w`, so `Union{X,S}` passed between X and X | n445 |

**1247.** The meet is x then, not a narrower type: a meet may hold too much and never too little, and x is the answer for a type with variables too. Only an entry whose member meets x, and whose instance meets the set asked, makes it so: `typeintersect(Tuple{String}, X)` stays `Union{}`.

**1253**, three places:
- *Could `Type{S}` join X?* The answer was "where S could", from a time when a type value joined with its type. `X` cannot join itself, so "`Type{Type{X}}` in X" was final: inference folded the application to a raise and recorded nothing. When the entry came, the code ran past its end.
- *Whose entries does a walk visit?* The entries of `Type{Any}` are on `Any`'s TypeName, and each walk up the supertypes stops before `Any`. Neither their arrival nor their end was seen.
- *Codegen makes a type with constant parameters by the declared relation.* It ran inside inference's query, so it asked the memberships, with no record.

**1256** was wider than found. The bit that says "no membership can matter here" (`has_open_set`) looked at a type's own parameters. It looks at those of its closed supertypes too now, and so do the walks that list a type's sets. On the base, code and dispatch that asked `ShapeBox() isa (Box{T} where T>:Circle)` kept their answer when `Circle` became a `Shape` (`probes/supers.jl`).

## Next

The build of 1248 and of the meet with a kind; then the laws, `compare.sh`, the timing and the oracles.
