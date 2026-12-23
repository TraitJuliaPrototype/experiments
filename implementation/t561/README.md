# t561: does "a negative is recorded, or it is not folded" (compiler §4.8) hold with each caller responsible?

- **No.** 38 of the 271 places that ask are unrecorded and relied on, each shown by a program. The brief's limit was about five, so nothing is
  repaired here: the architecture is the finding.
- Julia: 21a661647d (`t527`), unchanged. Library: `wt/t527-tw`, 014af5b. No oracle was run, because no code of Julia or the library changed.
- The rule asked about: inference narrows by the memberships of today, and each "no" that code goes on with has an edge.

## The count (gate n241, `asks-allowed.txt`)

A place asks whether two types meet (`typeintersect`, `tmeet`, `⊓`, `hasintersect`), or goes on with the "no" of `<:`, `⊑`, `⊏`, `⋤`.

| Class | All | `hasintersect` | the meets | the orders |
|---|---|---|---|---|
| `none`: no set reaches it, or no membership can change it | 32 | 14 | 4 | 14 |
| `closed`: a closed build or a package's check | 28 | 4 | 3 | 21 |
| `wide`: a wrong "no" only widens or costs, or is blocked before its use | 115 | 2 | 2 | 111 |
| `recorded`: the frame or its caller records the absence | 14 | 3 | 7 | 4 |
| `def`: the meet or the order itself | 33 | 3 | 20 | 10 |
| **`wrong`: unrecorded and relied on, shown by a program** | 38 | 28 | 6 | 4 |
| `open`: the same form, with no program that shows it | 11 | 3 | 8 | 0 |

- `none`, `closed`, `wide` and `recorded` were given by reading, not by programs. For most of the 115 `wide` places a rule for the function's kind gave the class (an
  effect not proved, a join that gets wider).
- `closed` rests on "memberships are final". For a package's check, which runs in an open session, I did not probe that.

## What is wrong (E-926)

Each program is compiled and run, a type joins the set, and the old code is compared with code compiled then. `logs/<program>-21a661647d.log`.

| Program | What | Wrong |
|---|---|---|
| `builtin.jl` | a value known only by a set where Julia takes a type of its own | 37 of 55 asked (8 more not asked: the library refuses the membership) |
| `builtin2.jl` | more such forms, and forms as a user writes them | 13 of 21 |
| `cond.jl` | a condition about the set, proved in a predicate or used in `ifelse` | 4 of 18 |
| `declared.jl` | an operation of two traits, their declared results met | 3 of 3 |

## Findings

- **572: the process crashes (signal 4), rarely a wrong answer.** `r.q ? 1 : 2` with `r.q::Q`, compiled before `@implement Q Bool`. Inference finds that a `Q` is
  never a `Bool`, ends the code there, and records nothing. After the declaration the test passes and the code runs into its end.
  - The same at `while`, `ifelse`, `any(::Vector{Q})`, a field's name or index, a global's name, a memory's index or length, an order, a type value, `ccall`,
    `invoke` with a method, the end of a splatted iterator.
  - Wrong answers without a crash: `Int <: r.q` stays `false`; `(r.q, 1) isa Tuple{Q,Int}` stays `true`; the error of `Core.sizeof(r.q)` is dropped.
  - 32 places: 28 of `hasintersect`, 4 of `Int <: name || Symbol <: name`.
- **573: a silent wrong value, or a false TypeError.** Two facts about one value are met, and the meet leaves out what is in no set today.
  - `y = h.u::Union{A,B}; Core.ifelse(isq(y), y, A(0)).v`, and a predicate of two arguments: after `@implement Q B` the bits of a `B` are read as an `A`'s
    (`cond.jl`). It is finding 527's fault at the operator `⊓`, which t527 did not look at. 4 places.
  - An operation that two traits declare, `::Q` and `::Union{A,B}`: the caller asserts `A`, and raises a TypeError for a right `B` (`declared.jl`). 1 place shown, 4 like it.
- **574: a crash in code compiled after the declaration too.** `tuple(x...)` where `iterate(x)` is known by a set that has `Tuple{Int,Int}`. `typeintersect(Q, Tuple{Any,Any})` is
  empty although `Tuple{Int,Int}` is in both. No edge repairs that: the answer is wrong in its own world. 1 place.
- In v1.13.2 too, not ours: `Core.memoryrefoffset(Core.memoryrefnew(ref, i, true))` gives 1 for `i == 2` where `i` is not constant.

## The better architecture (E-927: a trial, not built)

- **`hasintersect` in the compiler answers "no" only where no membership could change it.** `trial.jl` defines it so in the session, one definition.
  - `builtin.jl`: 37 wrong before; with the one definition 6 (`builtin-trial1.log`), all at `Int <: name || Symbol <: name` (that log also shows 8 refused
    memberships as WRONG, from before the program named them). With that question asked by
    `hasintersect` too, 0 (`builtin-trial2.log`). `builtin2.jl`: 0 (`builtin2-trial2.log`).
  - **One of these zeros is not right.** "splat, its element" (574) gives `()` in old and in new code, where `(1,)` is right. The programs compare old code with new, and
    cannot see it. It needs a repair of its own in `inferiterate_2arg`.
- **The change, estimated by reading:** about 40 lines.
  - One definition in `typeutils.jl` instead of the import from Base. The 28 places stay as v1.13.2 has them.
  - `may_intersect` goes away: 7 of its 8 uses become v1.13.2's lines again (the eighth is in code of ours). So **our difference to Julia's compiler shrinks**, where a repair of each place would add 28 lines to it.
  - The places that record (`isa`, `<:`, `invoke`, tuples, a closure's call) ask the raw question by another name: about 6 lines.
  - Two lines for the field's name, a few for the iteration.
- **The meets cannot get a safe default without the frame.** `⊓` (4 places) and the declared results (5) take `relied_meet`, as t527's do. The gate holds the rest.
- Not measured: the cost of the trial's definition. It adds a flag test after an empty meet, as `may_intersect` does now. Code that the crash ended becomes code that tests and goes on, so its
  types get wider (the "inferred" column of the logs).

## The gate (n241)

- `../gates/n241_compiler_asks_classed.jl` lists every place in `Compiler/src` and fails at one that `asks-allowed.txt` does not name with a class and a reason. `list` prints
  the places. Its controls are six added questions, each found.
- It passes now, with the 38 `wrong` and 11 `open` places named.
- **What it does not see:** a question behind another name or in codegen or the runtime; a "no" kept in a variable; whether a class is right; a place that stops recording while its
  count stays.
- n242 is not used.

## Rule choices (mine)

- The gate counts places by function, as n170 does, so that a moved line does not fail it.
- The `<:` family is in the list only where the "no" is used. Listing the positive uses would double the list, and §4.8 has its own function for them.

## How to run

- `tools-local/onnode.sh -c 12 -m 40G -- bash <this directory>/run.sh builtin <label>` (also `builtin2`, `cond`, `declared`). With `TRIAL=1 NAMES=1` before `bash`: with the trial.
- `julia implementation/gates/n241_compiler_asks_classed.jl`.
