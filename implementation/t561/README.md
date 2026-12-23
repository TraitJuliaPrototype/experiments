# t561: a "no" about a set is asked by one question of the compiler's own (compiler §4.8)

- **The answers are right, and loading costs too much.** The repair of findings 572, 573 and 574 is built. No program is wrong any more, and inference costs what it did.
  Loading `TraitDifferentialEquations` costs 11 % more instructions, over the task's limit of about 2 %. The stage stops there: the cost is located, not repaired.
- Julia: `t561` 254584c9ce on 09a15b530a. Library: 0624bcd (`wt/b5s1-tw`, read only).
- The audit that led here, with its counts, is the second half of this file.

## The rule as built

- **`hasintersect` in the compiler says "no" only where no membership could change it.** It replaces Base's by one definition in `typeutils.jl`. With a frame it records the
  absence instead. In a closed program the memberships are final.
- Who records by hand asks `intersects_now`: the members of today. `may_intersect` is gone.
- A field's or a global's name is asked by the same question, not by `Int <: name || Symbol <: name`.
- **Meets** (573): the conditions (`ifelse`, a predicate's result, a condition passed on) and the declared results of one operation take `relied_meet`.
- **574** at its rule: where a set could hold the step of an iteration, the elements are `Any`.
- **"No type object is in the set" became a pair that can be final** (`jl_membership_final`, one line of the runtime). This was not in the task:
  - A member `Type{Int}` sits in a tuple as a `DataType`. So a tuple of a `Q` is `Tuple{Union{Q,Type}}` unless "no type object is a `Q`" is recorded.
  - With the default alone, `for x in v` over a `Vector{Q}` lost its types: `iterate` returns a tuple. Three files of the library's tests failed, and the trimmed `table` build had 942 errors.
  - A tuple's type records the pair now, and so does a vararg's, once its frame exists. `precise.jl`: every row as precise as on the base (`logs/load.log`).

## Checks

| What | Base (09a15b530a) | Stage |
|---|---|---|
| `builtin.jl`, 55 asked | 37 wrong | 0 |
| `builtin2.jl`, 35 rows | 20 wrong | 0 |
| `cond.jl`, 18 | 4 wrong | 0 |
| `declared.jl`, 3 | 3 wrong | 0 |
| gate n242 (572, 574) | the process ends, signal 4 | OK |
| gate n243 (573) | a `B`'s bits as an `A`'s | OK |
| gate n241 (every place that asks) | fails | OK: 205 places, none `wrong`, none `open` |
| `../t527/fuzz.sh`, seeds 1 to 700, 17955 questions | 0 wrong | 0 wrong |
| m510's `odd`, `user`, `callset`, `over`, and `fuzz` in two modes | | the same lines as the base; `callset` has 5 wrong on both |
| m510's `plainmeet`, `plaininfer` | | the same as v1.13.2 |

- The programs compare old code with fresh code, and fresh code with an expected value: the same code at a field that names no set.
- Two of the base's 20 in `builtin2.jl` were wrong in fresh code too: old code of `iterate` and of a vararg's callee, still in use.
- **The oracles** (`../oracle-runs/merge-t561/`, 254584c9ce): all nine run, only known failures. corpus 259 of 317 pass and 58 known; gates 238 pass, n75 (289)
  fails; lib `declsigs.jl` (309); suites E-373 (2); base `ambiguous` (304, 2); scan E-615 (2); record 755 known (299, 308, T-207, T-208, T-248); sagc 0 findings; mbuilds 4 builds, 0 errors, equal
  output. The record's dynamic calls: 74468, on the base 74512 (`merge-b5s1-m1`).
- `mbuilds` reads the checkout `R/TraitWorld` (0624bcd), not `LIB`.

## Cost (E-933)

Instructions of one process, three runs (`cost-base.log`, `cost-fix.log`, where the noise is). The instances are inferred again one by one.

| | inference, base | stage | `using` it, base | stage |
|---|---|---|---|---|
| TraitDifferentialEquations | 40.80 G | 40.97 G (+0.4 %) | 3.833 G | **4.258 G (+11 %)** |
| TraitMakie | 35.44 G | 35.45 G | 2.469 G | **2.561 G (+3.7 %)** |
| TraitTables | 29.73 G | 29.69 G | 1.594 G | **1.678 G (+5.3 %)** |
| an eighth of Base's image | 40.25 G | 39.72 G (−1.3 %) | | |

- **No result of plain code is wider.** Of about 60 500 instances in Base's image, 2 differ, and both are narrower (`Core.Typeof` and `signature_type` at `Callable`). In the three packages
  no kept result differs. 8 of TDE's 4419 instances are missing after loading, for the reason below.
- An earlier build of the stage showed +7 % on TraitTables' inference. That was the size of Julia's cache of tuple types: the session is at its edge, and the table had grown on one arm
  only. With it grown on both arms: 29.65 G and 29.58 to 29.65 G (`cost-tuplecache.log`).

### Where loading pays (E-934, `load.sh`)

- **The edge of (`Callable`, `Type`) is never valid at load.** Its lookup, `implements(Type{<:Callable}, Type{<:Type})`, finds Base's `implements(Type{Callable}, Type{S}) where S<:Function`.
  The two families share only `Union{}`, which is no member. The code that recorded the edge is dropped at every load: TDE's verification log has 88 entries, the base's 7. Finding 579.
  - An abstract type's final cell has the same form, so it can fail the same way. I did not try one.
- **Each such lookup takes about 0.8 ms.** The signature is open in both parameters, so the lookup scans the methods of `implements`. TraitTables loses no code and pays 5 %. Finding 580.
- **Two repairs, not built** (proposals):
  1. A match at `Type{Union{}}` is no membership: skip it where the edge is validated and where its worlds are asked.
  2. For a set without parameters, write the signature at `Type{Q}` instead of `Type{<:Q}`, so that the lookup can use the method table's index. Or validate each signature once per load:
     there is one object per pair.

## The difference to Julia's compiler

- **It does not shrink**, against what the audit expected: `Compiler/src` differs from v1.13.2 in 6232 lines before and 6289 after (`diff -r`, lines of either side, comments included).
- The places that ask are Julia's lines again (`ssair/passes.jl` has no difference left). The meets, the tuple and the vararg need the frame, and add more than that saves.

## What would show this architecture wrong too

- A new caller of `hasintersect` is safe without thinking. A caller of another question is not: `typeintersect(...) === Union{}`, `tmeet`, `⊓`, and a "no" of `<:` or `⊑`. n241 lists these, and
  fails on a new one and on Base's own `hasintersect`. It is their only guard. It sees no question behind another name, nor codegen or the runtime.
- The meets have no like default. A safe `⊓` would have to keep what it cannot record, and it has no frame to record in. An operator that takes the frame would be the default; it
  would change Julia's lattice interface at every use.
- **The default costs precision where nobody expects it.** The tuple was found by the library's tests and the trimmed builds, not by the programs, the gates or the dump of kept results. Another place
  where "yes" widens trait code would show the same way: a loss, not a wrong answer.

## Left open, not checked

- The cost at load, above. After its repair the oracles run again.
- The iteration of 574 gives `Any` where a set could hold the step: right, less precise. Not measured.
- A tuple type made in the optimizer (a vararg inlined) or by the meet of a partly known tuple has no frame, and stays `Union{Q,Type}`: right, less precise. Not measured.
- `narrow_opaque_closure!`, `matching_cache_argtypes` and `apply_type`'s `Union{x}` of a union: repaired by reading; only the last has a row that failed before.
- A package's check (`closed_package`) with the new question: not probed.

## Findings

- **579**: the absence edge of an abstract family meets a disjoint family's membership at `Union{}`, and is never valid at load. Shown for (`Callable`, `Type`).
- **580**: the lookup of an absence edge open in both parameters scans `implements`: about 0.8 ms each at load.

## Rule choices (mine)

- "No type object is in the set" is a negative that can be final, as an abstract type's.
- `hasintersect` leaves n241's list: its "no" holds in every world. The gate watches the raw questions.

## How to run

- `run.sh <program> <label>`, `cost.sh <label>`, `load.sh` in this directory, through `tools-local/onnode.sh`; `TREE` and `LIB` name the trees. The earlier random programs: `../t527/fuzz.sh` and
  `../t527/earlier/run.sh` with `DEP` for the depot.

# The audit (on 21a661647d, before the repair)

## t561, the audit: does "a negative is recorded, or it is not folded" (compiler §4.8) hold with each caller responsible?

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

## Rule choices (mine)

- The gate counts places by function, as n170 does, so that a moved line does not fail it.
- The `<:` family is in the list only where the "no" is used. Listing the positive uses would double the list, and §4.8 has its own function for them.

## How to run

- `tools-local/onnode.sh -c 12 -m 40G -- bash <this directory>/run.sh builtin <label>` (also `builtin2`, `cond`, `declared`). With `TRIAL=1 NAMES=1` before `bash`: with the trial.
- `julia implementation/gates/n241_compiler_asks_classed.jl`.
