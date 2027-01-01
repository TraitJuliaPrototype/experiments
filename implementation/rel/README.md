# rel (E-1032): which relation an operation asks, repaired at the rule

**The question.** Stage `laws` (E-1024) found operations that answer by the wrong relation, or whose answer no change of a membership ends. Which rule is behind each, and does a repair at the rule keep every right answer?

**The baseline.** v1.13.2 for plain code; the laws of [types as sets](../../../writeup/plans/2027-01-01-types-as-sets.md) for trait code.

**What would change the design:** a repair that costs right answers, or plain types answered otherwise than in v1.13.2.

**Base of the comparison:** julia `next` ad32c3a416, TraitWorld eee5c84. **Built:** julia `rel` 296fe8f1d9, TraitWorld `rel` 4183862. Machine: PIK compute nodes, shared. The laws, `compare` against plain and the time were run on dd689440c5, one commit before the head; that commit tells the checker of GC roots what is rooted and changes no rule (some headers say `+dirty` for it).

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

**1248** is the one rule that takes answers away, and it is a choice ("mine", on the main session's proposal). Every yes that became a no is of its shape (below). The bounds count as one type where the declared types say so: `Vector{<:X}` written twice is one. Only a variable whose bound names a set is concerned, and only in an invariant position: `Tuple{Int} <: (Tuple{T} where X<:T<:X)` stays true.

## Programs before and after

| Finding | Program | Base | rel |
|---|---|---|---|
| 1247 | `@implement X Tuple{Int}`: `typeintersect(Tuple{Any}, X)` | `Union{}` | `Tuple{Any}` |
| 1247 | `h(::X)`, `h(::Any)` at `(1,)`: behind `::Tuple{Any}` in compiled code, and by itself | `(:other, :member)` | `(:member, :member)` |
| 1250 | `@implement Y Type{Int}`, `Y <: X`: `Int isa All{X,Y}` | `false` | `true` |
| 1250 | the same: `typeintersect(DataType, All{X,Y})` | `Union{}` | `DataType` |
| 1253 | `f() = W{Type{Type{X}}}`, then `@implement X Type{Type{X}}`, then `f()` | the session dies, "Unreachable reached" | `W{Type{Type{X}}}` |
| 1253 | `f() = W{Type{Any}}`, a member, then `delete_membership(X, Type{Any})`, then `f()` | `W{Type{Any}}` | `TypeError`, as asked fresh |
| 1256 | `S <: A{X}`, `Int` in X: `subtype_declared(S, A{T} where T>:Int)`, `subtype_declared(A{X}, …)` | `(true, false)` | `(false, false)` |
| 1256 | `typejoin(A{T} where T>:Int, S)` after `@implement X Int` | `A{T} where T>:Int` | `A`, as before it |
| 1256 | `ShapeBox() isa (Box{T} where T>:Circle)` in code compiled before `@implement Shape Circle` | `false` | `true`, as asked fresh |
| 1249 | `@trait B <: A; @implement A B; delete_membership(A, B)` | `B <: A` is false | refused; `B <: A` stays |
| 1248 | `@implement X Int`: `Vector{Union{X,Int}} <: (Vector{T} where X<:T<:X)`, `<: Vector{X}` | `(true, false)` | `(false, false)` |

## Results

| | Result | Log |
|---|---|---|
| Gates n440 to n445, product setting and `--compile-by-facts=all` | rel passes all twelve, the base fails all twelve | `logs/gates-{rel,base}.log` |
| `laws.sh`, 2,113 worlds, 32.7 million questions | nothing new; 1247, 1248, 1249, 1250, 1253 (both halves) and 1256 are gone | `logs/laws.log` |
| `laws.sh --all`, seed 2, 1,446 worlds | the same | `logs/laws-all.log` |
| `laws.sh … plain` | nothing new | `logs/laws-plain.log` |
| `compare.sh` without traits, 12,822 worlds, 24.6 million pairs for each question | no answer differs | `logs/compare-plain.log` |
| `tjoin`'s pairs of plain types | 131,839 and 76,452 lines, equal to v1.13.2's | `logs/tjoin/plain.log` |
| `typejoin` of numeric types, in the image | 62.9 ns on the base, 64.5 ns on rel (medians of five) | `logs/tjoin/time.log` |
| the same source compiled anew in a session, four copies | 62.1 to 64.3 ns on both; one round of three on rel 69 to 70 ns | `logs/join-copies.log` |
| `typejoin` of other types; `==` | 148.0 and 150.2 ns; 36.6 and 35.4 ns on numeric types, 41.6 and 41.1 ns on others | `logs/tjoin/time.log` |
| Inference of 3,900 methods | 21.1 s and 20.9 s | `logs/tjoin/time.log` |
| The static check of GC roots, `subtype.c`, `gf.c`, `jltypes.c`, `builtins.c` | 0 findings | by hand, in scratch; the oracle `sagc` runs it again |

So the 1.6 ns of a numeric join in the image is where the code lies: compiled anew it takes the same time on both.

@@COMPARE@@
## Choices made here ("mine")

- **The meet of a tuple type with a set is the tuple type itself.** Not the union of the members' parts, and not `All{X,Tuple{Any}}`, which has no normal form for a tuple.
- **`Type{S}` may join any set,** whether S could or not. Code that rests on a no for a type value records it.
- **`has_open_set` covers the parameters of closed supertypes, not a set above the type.** What a type is through a set above it is asked at a type that names the set.
- **A declared supertrait is refused by what the declaration gives now,** compared with the entry's instance. A further membership of the same trait at other inputs can still be taken back.
- **1248** as above.

## Not done

- **The nine oracles.** They run once on the merged head. What to look at there: `record`, since a no for a type value is recorded at more places.
- **1252, 1254, 1255** do not fall to these rules. 1254 in part: the normal form of `W{T} where Int<:T<:Int` is made without asking the bound, so `Tuple{W{T} where Int<:T<:Int}` gives `Tuple{W{Int}}` with `Int` not in X; a type made around it then asks the bound of `W{Int}` and raises. Why a plain bound keeps the variable there was not looked at.
- **934 and 442** stand: a method that relates two arguments keeps its yes after a removal. Gate n443 leaves that question out after the removal, and says so.
- **Found and not repaired (1322):** with `@implement P{T} Tuple{T,T} where {T<:Number}`, `(1, 2.0) isa P` is true, though it is no `Tuple{T,T} where T<:Number`; and a method that reads T raises `UndefVarError`, at `(1, 2)` too, which is in `P{Int}` and in `P{Number}`. Shown on the base (`probes/diagonal.jl`).

## For the merge

- **`julia_internal.h` with `result`:** both add declarations after `jl_has_open_set`. Keep both blocks.
- **The bit `has_open_set` is stored in images.** Build the image anew; `KEEP_IMAGE=1` over an older image keeps the old bits.
- **A walk that lists a type's sets by its parameters must take its closed supertypes along** (`jl_super_naming_set`), if its answer ends or keeps code. `result` has a new walk, `names_set` in `datatype.c`. It asks whether a signature names a trait in its text, so it can stay as it is.
- **`result`'s `jl_result_has_open_place`** reads the same bit, so it now says yes for `S <: Box{X}` too. That only adds a test.
- **`next_with_entries`:** a walk over entries that stops before `Any` misses those of `Type{Any}`.
- **`tools/laws/expected.jl`** lists the seven repaired rules in `REPAIRED`. A head without this stage fails `laws.sh`, as meant.
- **`btime` and `noread`** merge without a conflict, in Julia and in the library.

## Files

| File | |
|---|---|
| `common.sh` | the arms: `base`, `rel`, `plain` |
| `probe.sh` | a program on an arm |
| `gates_by_name.sh` | the gates n440 to n445 on an arm, in both settings |
| `probes/supers.jl` | a type whose supertype names a set |
| `probes/changed.jl` | the answers that changed from no to yes |
| `probes/diagonal.jl` | finding 1322 |
| `of_tjoin.sh`, `join_copies.sh`, `named_gates.sh` | `wrap`'s scripts on these arms |

## Next

Nothing of the stage. After the merge: the nine oracles, `laws.sh` and `compare.sh` on the merged head.
