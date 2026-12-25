# ends: every "no" that a call was given ends when a later definition makes it a "yes" (E-988, finding 750)

**Builds.** Base: julia fcec20aeef (`wt/rec-julia`), TraitWorld f665c26. Stage: julia f62ad2edb9 (`wt/ends-julia`), TraitWorld 1a8859d (`wt/ends-tw`), both on branch `ends`. The first line of each log names its build.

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

In `src/gf.c`. `src/datatype.c` hands the calls' list on through an activation, `src/typemap.c` has a visitor that skips functions, `src/staticdata.c` one line for trimmed images. 432 lines in, 37 out.

1. **The walk asks the calls, not the variable.** For the methods with a variable at two places, it reads the calls for which an answer is kept: instances, the narrower calls that reached a wide instance, the dispatch caches' entries, and the edges of calls without a method. A call is replayed at a method where the method did not match it in the world before and matches it now, at exactly the part that the method takes (`related_call_targets`). Whatever type the variable takes, the call says it. (a, b, c)
2. **The record of a lookup's "no" follows the call's declared supertypes too** (`drop_position`). (d)
3. **"Applied before" means: matched in the world before.** Asked of a previous method too, and asked as the lookup answered it (`replay_matched_before`). (e, and the sixth)

**What it ends too much: nothing that the tests find.** A replay is at a call that the membership changes, so its callers end because their answer changes. In `over.jl` no caller ends whose answer stays, over twelve memberships and 248 callers, on the base and on the stage.

**Its cost.** The list of calls is made once for a membership, and once for a package's activation. The old way replayed every method of its list at every walk (125 of them, three walks and more for a membership). The new way replays none where no call changes, so `@implement` is faster than on the base.

**A trimmed image leaves the index out.** The list of relating methods is longer now (1,854 with the ports loaded, 125 before; `walk.log`), and an image keeps what the index names. The build before this one (b669d9baa0) made the smallest trimmed programs 2 MB larger (6.43 MB for 4.37; its logs were replaced by the final build's). A trimmed image defines no membership, so it now holds none of them: 4.16 MB, smaller than on the base (`logs/comp/trim-pnb1.log`, `../rec/logs/comp/trim-pnb1.log`).

## The new predicates, each condition where it holds and where it fails

| Predicate | Holds | Fails |
|---|---|---|
| `sig_relates_arguments`: a variable at two places | `t(::Type{T}, ::T)`, `g(::T, ::T)`, `t(::Type{T}, ::S) where S<:T` (`relate-*.log`) | `f(::Vector{T})`: one place, not listed; its answers are the set's own replay (`over-*.log`) |
| the same: one of the method's own types bounds it by a set (`Method.declared_covers` bit 3) | `t(::Type{T}, ::Fi{T})`, `struct Fi{E<:Q}`: asked at calls that name no set (`noset-*.log`) | `t(::Type{T}, ::Vector{T})`: asked only at calls that name a set |
| `call_names`: the call names a set of the walk, and the member can be in it | `t(P, d)`, `t(Union{Nothing,X}, d)` (sweep, types `P` and `Union`) | a caller at a type in no set, or of another trait: not ended (gate n302 part 5, `over-stage.log`) |
| `declared_bound_names`: the bound names a set *of this walk* | `Fi` at a membership of `Q` (`noset-stage.log`) | `Fi` at a membership of another set: nothing asked (`bounded=0` in the walk's log) |
| `drop_position`: the call's declared supertype | `f(su::Su)`, `f(v::Vector{<:X})` (`callside-stage.log`, rows 5 to 20) | another member of the set: the method at `D` is not taken (gate n302 part 6) |
| `replay_matched_before` at a previous method | `f(::X) = 1; f(::X) = 2` before `@implement` (rows 21 to 25) | `f(C[])` at a type already in `X`: matched before, its answer stays (row 26) |
| `_FAILED_IN`: a later world | a method corrected or added (`failed-stage.log`) | nothing defined: the same error, one check a world (gate n304) |

## Finding 338: a failed check stays failed

The library keeps the answer of a member's first check. A failure was kept for ever, so a corrected method did not help. A failure now answers for the world it was made in: in a later world the check is made again (`src/implement.jl`, `_FAILED_IN`). A pass is kept as before. Of 75 answers in `failed.jl`, 32 stayed the failure's on the base, 0 on the stage. The repair is 5 lines, so it is in.

# The sweep

`cases.jl` generates the programs. A case is a route (20: the member itself, its abstract type, a subtrait, the element of a family, a family over a bound, one and two levels deep; each for traits with and without a parameter), a way to write the trait in the question (`X`, `Union{Nothing,X}`, `P`, `P{Int}`, `P{<:Real}`, …) and a question (66: calls, stores, fields, bounds, `isa`, `<:`, `hasmethod`, `applicable`, conversions, relations). Eight more cases add a method; 3308 cases in all. Each is asked by callers compiled before (at a constant, an argument, a `Ref{Any}`, a union), by one compiled after, and by new code; at the member, at another member and at a type in no set. Every answer is compared with the same program with the definition first.

| | Base | Stage | Logs |
|---|---|---|---|
| In a session: 46,312 answers, of which the definition changes 15,038 | 5,255 wrong, in 1,471 cases | **0 wrong** | `sweep-base.log`, `sweep-stage.log` |
| Across package images, in four orders: 324,184 answers | 29,274 wrong, in 1,296 cases | **0 wrong** | `images-base.log`, `images-stage.log` |
| 108 programs with the user's own relations | 96 wrong, 48 of them end by signal 4 | **0 wrong** | `relate-base.log`, `relate-stage.log` |
| 26 rows: the set in the call's type alone; a method defined twice | 12 wrong | **0 wrong** | `callside-base.log`, `callside-stage.log` |
| 75 answers after a failed check (338) | 32 wrong | **0 wrong** | `failed-base.log`, `failed-stage.log` |
| `m510/rand.jl`, 200 seeds | 0 wrong | 0 wrong | `old-rand-base.log`, `old-rand-stage.log` |
| `m510-review/fuzz.jl`, 200 seeds | 14 seeds wrong | 6 seeds wrong, all after a membership was taken back (934) | `old-fuzz-base.log`, `old-fuzz-stage.log` |
| The same fuzz with no membership taken back, 600 seeds, 569,964 answers | 553 wrong, in 22 seeds | **0 wrong** | `fuzz-keep-base.log`, `fuzz-keep-stage.log` |

The four orders: the callers in the session and the definitions in a package; the callers in images and the definitions in the session; the callers' package loaded before the definitions' package, and after it.

The random programs of `m510` and of its review were run too, since a sweep finds only what its author thought of. They found c, d, e and the sixth: my sweep had 0 wrong answers before I read their rows. The forms are now in the sweep.


# What holds, against what decides

| | Criterion | Verdict | Logs |
|---|---|---|---|
| 1 | 750, in the session and from an image; the sweep | **Holds.** 750 is right in all orders; 0 wrong answers of 46,312 and of 324,184 | `late-cell3-stage-{a,b,c}.log`, `gate-n303-stage.log`, the table above |
| 2 | Ends no more than needed | **Holds.** Loading TraitWorld ends 47 code on both, the five ports 1,536 on both. A new type in each of the library's 22 traits, with the ports loaded: 182 on both; in a trait of one's own: 0 on both. `over.jl`: no caller ended whose answer stays | `cost.log`, `over-stage.log` |
| 3 | Plain code: a package load, code ended | **Holds.** Four plain packages load in 1.255 G instructions (base 1.252) and end 163 code on both. v1.13.2 ends 157; the 6 are the base's | `cost.log` |
| 3 | Plain code: the time of a method definition | **Missed as measured, by where the linker puts a function.** +8 to +9 % (311 against 285 us; `convert` without packages 305 against 283). Instructions: +0.3 %. See below | `cost.log`, `place.log` |
| 4 | `@implement` at most 5 % slower | **Holds: faster.** With TraitWorld alone -30 % (a set), -35 % (with a parameter), -53 % (a family's bound). With the ports -71 %, -74 %, -79 % (34.9 to 58.9 ms before, 10.3 to 12.1 ms now) | `cost.log` |
| 4 | The target session at most 2 % slower | **Holds.** Medians of 5 rounds: 6.40 s against 6.91 s (-7 %; the rounds spread from 4.7 to 8.2 s on a loaded node, so this says no more than "not slower"). Its four `@implement`: 0.128 s against 0.334 s, in every round | `session.log` |
| 5 | The oracles | **Hold.** Known failures only: gates 282 passed, n75 and n130 fail; `sagc` 0 findings in 12 files | `../oracle-runs/ends/summary.md` |
| 5 | `comp/run.sh` | **Holds.** The same verdicts. Order of rows, names, times and the binaries' sizes differ | `logs/comp`, against `../rec/logs/comp` |

**The time of a definition.** The extra cycles are in `apply_cl`, the interpreter of Julia's own lowering, which the stage does not touch. Its code has the same size in both builds, and lies elsewhere. `place.sh` links the stage's same objects with 0, 16, 32 and 48 bytes before that code: 305, 286, 281 and 283 us, against the base's 281. So 16 bytes decide it, and the next change to the runtime moves it again. The build before this one (b669d9baa0) measured -0.6 to +2.2 % on the plain function (its `cost.log` was replaced by the final build's). A definition of `convert` with the ports loaded takes 0.4 % fewer instructions than on the base (`convert-cost.log`).

**Loads are cheaper:** TraitWorld 1.66 G instructions for 1.97, the five ports 5.55 for 6.01 (`cost.log`).

# Findings

- **750** Repaired: the walk asks the calls. Gates n302, n303.
- **540** Repaired by the same rule (a method whose type's declaration names the set). `callset.jl` of `../m510-review`: 5 wrong on the base, 0 now.
- **338** Repaired: a failed check answers for its world only. Gate n304.
- **930** A user's own method that relates two arguments by a variable had 750's fault with no error: the fallback's answer stayed, or the process ended by signal 4. 96 of 108 programs. Repaired.
- **931** The record of a lookup's "no" (compiler §4.8) followed the method's declared supertypes and not the call's: `f(::AS{D})` called at a `Su <: AS`. Repaired.
- **932** A method defined twice at the prompt, then `@implement`: the call stayed a `MethodError`, for traits with and without a parameter, in every one of its sweep cases. A user who corrects a method before the membership meets it. Repaired.
- **933** A match dropped because its meet holds no type was taken for one that applied before (`unmet.jl`). Repaired.
- **934** Open. After a membership is taken back, a "yes" that a relating method gave stays, for old and new code (`removal-stage.log`; the same on the base). It leaves 6 of the fuzz's 200 seeds wrong. Proposal: the removal's walk asks the same list of calls the other way, about 15 to 40 lines.
- **935** A trimmed image held every method on the walk's list for that reason alone. Repaired: the smallest programs are 5 % smaller than on the base.
- **936** The time of a method definition moves by 9 % with the place of `apply_cl` in the library (above). A stage that measures definitions between two builds should compare instructions too, or run `place.sh`.
- **937** Compiler §5.5 still says "replayed at each set in the variable", and §4.8 "the method's declared supertypes". Both lag the code until the catch-up.

# Rule choices (all mine)

1. A membership replays a relating method at the kept calls it changes, not at the set in the variable.
2. A method relates two places if one variable is at both, whatever the places are. No list of forms.
3. A call that names no set is asked only against the methods whose own types bound the variable by a set of the walk. No other call can change without naming the set.
4. A failed member check is made again in a later world, whichever definition made the world. It costs one check per world, and only for members that failed.
5. A trimmed image keeps no list for memberships.

# What is left

- 934, the reverse direction.
- Two older paths still use the old list: the list of replays told ahead (`membership_replay_sigs_one`), and the walk that only clears fast paths at an image's own sets. The image sweep found no wrong answer through them. I did not look for one by reading.
- The sweep defines memberships in one package at a time. Two packages whose memberships only together make a "yes" are covered by the family routes in a session, not across two images.

# Run it

`tools-local/onnode.sh -c 32 -m 150G -t 4:00:00 -- late.sh` with `A=base` or `A=stage` runs the sweep and the images. The others name their command in their first lines. The trees are in `common.sh`.
