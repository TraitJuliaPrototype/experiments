# ends: every "no" that a call was given ends when a later definition makes it a "yes" (E-988, finding 750)

**Builds.** Base: julia fcec20aeef (`wt/rec-julia`), TraitWorld f665c26. Stage: julia branch `ends`. The first line of each log names its build.

## What decides (written before the first run on a changed build)

1. 750 answers as when the membership came first, in the session and from an image. The sweep has 0 wrong answers, or each one left is named with its cause.
2. It ends no more than needed: the instances ended by loading the usual packages and by unrelated memberships are as at the base, or each more is named with the rule that requires it.
3. Plain code is untouched: the time of an ordinary method definition and of a package load without traits is within the noise. No plain instance is ended that v1.13.2 does not end.
4. An `@implement` at the prompt is at most 5 % slower. The target session (`sc2/sessions`) is at most 2 % slower without its builds: by turns, 5 runs, medians.
5. The full oracles show known failures only; `comp/run.sh` gives the verdicts of `rec/logs/comp`.

# What was wrong

The user's case (finding 750). `store(c)` puts `c` into a `Vector{Col}`. It is compiled while no `Vector{Dose}` is a `Col`, so the call of `convert(::Type{T}, x::T)` at `(Type{Col}, Vector{Dose})` finds no method. The caller keeps an edge: "no method at this call". `@implement Cell Dose` puts `Vector{Dose}` into `Col`, and now the method applies.

- **Which edge holds the "no".** The edge of a call without a method, in the method table's `backedges` (`logs/trace-base.log`). Not the dispatch cache, and not the membership's own record: `isa` and `<:` hold an edge at `Core.implements`, which the membership's method ends. That is why they were right.
- **Why it stayed.** `convert(::Type{T}, x::T)` names no set, so a membership cannot find it by the set. The walk (compiler §5.5) had a list of such methods and replayed each with the variable set to *each set instance of the walk*: `Type{Col{Dose}}`. The edge is at `Type{Col}`, the trait written bare. `Type{Col{Dose}}` and `Type{Col}` have no value in common, so the edge was left.
- **Why the trait without a parameter was right.** Such a trait is its own only instance: `Type{X}` is the edge's type.

The user's own methods of this form had the same fault. Nothing says so there: the caller gets the fallback's answer, or ends the process by signal 4, since the code after a call without a method is compiled as unreachable (`logs/relate-base.log`).

## The rule that was incomplete

"A membership replays the methods whose signature names its set; one that relates two arguments by a variable, at the set in the variable." Five things it did not see. Each is a call that a method matches only since the membership:

| | The call and the method | What was missing |
|---|---|---|
| a | `t(P, d)`, `t(Union{Nothing,X}, d)`, `t(P{<:Real}, d)` against `t(::Type{T}, ::T)` | The variable takes any type *made of* the set, not only its instances |
| b | `t(::Type{T}, ::Vector{<:T})`, `::Tuple{T,Int}`, `::S where S<:T`, `; x::T`, `g(::T, ::T)` | The list held only methods with the variable itself as an argument |
| c | `f(::Type{T}, ::Fi{T})` with `struct Fi{E<:X}`; `f(D, su::Su)` against `f(::Type{T}, ::AS{T})` with `struct Su{E<:X} <: AS{E}` | The set is in a type's declaration, the method's or the call's (finding 540) |
| d | `f(su::Su)` against `f(::AS{D})`; `f(v::Vector{<:X})` against `f(::AbstractVector{D})` | The lookup's record of the memberships its "no" rests on (compiler §4.8) followed the method's declared supertypes, not the call's |
| e | `f(::X) = 1; f(::X) = 2`, then `@implement X D` | An overwritten method keeps its entry. The replay took it for "a method that applied before", though it applies by the same membership |

A sixth is of the same kind: a lookup drops a match whose meet holds no type (§4.8), and the replay counted that match as "applied before" (`unmet.jl`).

# The repair

In `src/gf.c`, and a list handed on in `src/datatype.c`:

1. **The walk asks the calls, not the variable.** For the methods with a variable at two places, it reads the calls for which an answer is kept: instances, the narrower calls that reached a wide instance, the dispatch caches' entries, and the edges of calls without a method. A call is replayed at a method where the method did not match it in the world before and matches it now, at exactly the part that the method takes (`related_call_targets`). Whatever type the variable takes, the call says it. (a, b, c)
2. **The record of a lookup's "no" follows the call's declared supertypes too** (`drop_position`). (d)
3. **"Applied before" means: matched in the world before.** Asked of a previous method too, and asked as the lookup answered it (`replay_matched_before`). (e, and the sixth)

**What it ends too much: nothing that the tests find.** A replay is at a call that the membership changes, so its callers end because their answer changes. In `over.jl` no caller ends whose answer stays, over twelve memberships and 248 callers, on the base and on the stage.

**Its cost.** The list of calls is made once for a membership, and once for a package's activation. The old way replayed every method of its list at every walk (125 of them, three walks and more for a membership).

## Finding 338: a failed check stays failed

The library keeps the answer of a member's first check. A failure was kept for ever, so a corrected method did not help. A failure now answers for the world it was made in: in a later world the check is made again (`src/implement.jl`, `_FAILED_IN`). A pass is kept as before. Of 75 answers in `failed.jl`, 32 stayed the failure's on the base, 0 on the stage. The repair is 5 lines, so it is in.

# The sweep

`cases.jl` generates the programs. A case is a route (20: the member itself, its abstract type, a subtrait, the element of a family, a family over a bound, one and two levels deep; each for traits with and without a parameter), a way to write the trait in the question (`X`, `Union{Nothing,X}`, `P`, `P{Int}`, `P{<:Real}`, …) and a question (66: calls, stores, fields, bounds, `isa`, `<:`, `hasmethod`, `applicable`, conversions, relations). Eight more cases add a method. Each is asked by callers compiled before (at a constant, an argument, a `Ref{Any}`, a union), by one compiled after, and by new code; at the member, at another member and at a type in no set. Every answer is compared with the same program with the definition first.

@SWEEP@

The random programs of `m510` and of its review were run too, since a sweep finds only what its author thought of. They found c, d, e and the sixth: my sweep had 0 wrong answers before I read their rows. The forms are now in the sweep.

