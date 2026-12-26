# late (E-1007): a method that comes before its member, and the price of a dynamic call in plain code

Finding 1018 repaired, with a second hole in the same rule. Finding 1060: the path of a dynamic call has v1.13.2's length again.

**Builds.** `base`: julia `sites` 52cd2771f3 (`wt/sites-julia`, read only). The stage: branch `late` of julia, **eb4d8e700c**. Part 1 is 8a1f563930, part 2 is 17a9383338. 3e394109a9 and eb4d8e700c take part 1's cost off a load, 827c3df8ee names roots for the analyzer. `next` is merged up to a15ed941b3 (stages mem, cycle, switch, memr part A, turn), so a figure against `base` holds those stages too. TraitWorld bf7c70a is not changed. v1.13.2: `julia-vanilla`. A log's first line names its build. `all` is `--compile-by-facts=all`; "product" is without it. Logs without a directory are in `logs/`. The machine was shared with two other builders.

# What holds at hand-in

| What | Wanted | Here | Log |
|---|---|---|---|
| `late_method.jl` | right in all orders | right in the three orders, product and `all` | `late_method.log` |
| Gate n363 (1018) | fails on `base`, passes | passes, product and `all`; `base` fails 68 rows, under `all` 4 | `gates-late.log`, `gates-base.log`, `late_method.log`, `gates-base-all.log` |
| Gate n364 (1060) | the same | passes at 277 instructions, bound 292; `base` 316 | `gates-late.log`, `gates-base.log` |
| Random programs | 1,000, 0 stale | 2,200 programs on the final build, 2,283,000 answers, 0 stale | `late-late-final.log` |
| The nine oracles, engine off | nothing new against `turn-off` | nothing new in eight. `record` read 295,546 calls: 646 rows, all known, 22 more than `turn-off` (below) | `../oracle-runs/late/` |
| The nine oracles, engine on | nothing new against `turn-on` | nothing new in eight (corpus 479 of 484, gates 330 of 333, `lib` 29 of 29). **`record` gives 2 rows that `known.txt` has not**; `turn-on` has no run of it (below) | `../oracle-runs/late-on/` |
| Plain code, product, 13 programs, instructions | within 1 % of `base` | −13.7 to +0.2 %. The three programs whose spread is wider than 1 % (`small_union`, `collect_generic`, `typed_kernel`) are read at 4,000 calls: −0.01, −1.02, +0.01 % | `plaincount-long.log` (10 programs, 400 calls), `plaincount.log` (3 programs, 20 calls), `plaincount-noise.log` |
| Images sys, sysfacts; the ports' | within 1 % | +0.08, +0.07 %; at most +0.10 % | `cost.log` |
| Making packages' images, instructions; their sizes | | −0.83 to +0.01 %; at most +0.02 % | `cost.log` |
| Load of TraitWorld; of all ports | within 2 % | −2.3; −1.0 % | `cost.log` |
| Upstream's session, pieces compiled, product; `all` | not more | 858; 978, as `base` in the same runs | `sessions-upstream-final.log` |
| A definition; a membership | within 2 % | −0.4; −2.3 %. **Not met in the gap itself: +3.5 %** (part 1) | `deftime-real.log` |
| A bare start; `using REPL` | | +0.05; +0.25 % | `start-final.log` |
| Inference of Base's functions, a round; a new function | | −1.8; 0.0 % | `infcost-final.log` |
| Recursive random programs, 200 seeds, 4 ways | 0 stale | 0 of 65,104 | `cyc-late-final.log` |
| `edge`'s and `drops`' random programs | 0 stale | 0 of 22,152 and 48,024; 0 of 12,000 and 43,200 | `random/` |
| Julia's own tests: worlds, precompile, reflection, `Compiler/invalidation` | as `base` | as `base`: 161, 457, 615 pass; `Compiler/invalidation` 3 fail of 109, the same three lines | `jltests-late.log`, `jltests-base.log` |

- **`record`'s 22 rows that `turn-off` has not.** 13 are the assertion `_declared_wider` in ODECore's `getproperty`, which the reference before it (`memrA`) had too. 9 are generic calls of `widenconst` in the compiler's own code. All match rows of `known.txt`. A second run on a new depot gives 647. Which of them come from this stage was not found out: a run of this stage before `turn` had 624.
- **`record`, engine on,** read 394,361 calls: 509 rows. `next` a15ed941b3, run for this, has 495 (`record-next-on/`). The 13 of ODECore are more here too. The 2 unknown rows are generic calls of `mapfoldl_impl` below `reduce` and `mapfoldl` in the corpus: the code dispatches where its bits say it does not, the kind of 308. `next` has other rows of the kind in the corpus. They were not looked into. "case corpus: no scan" is on `next` too.
- **`drops`' programs end more code early than needed:** 7,687 of 12,000 against 7,543, and 3,494 of 43,200 against 3,304 (the second on `next` too: `random-turn-julia/`). These are the pairs an insertion records and the compared meets of a replay. The programs are made of such cases; upstream's session ends nothing more.

# 1. 1018: every "no" ends when a membership makes it a "yes"

**The fault.** Code asks for `helper(x)` with `x::Vector{T} where T<:Equatable`. A method for `Vector{H}` is defined. `H` is no member, so the insertion says "the two do not meet" and leaves the code. That is a "no" about `H`'s membership, and nobody recorded it. `H` joins; the membership asks again the methods that name its set, and `helper(::Vector{H})` names none.

**Where such a "no" is taken** (each is a row of gate n363).

| Place | On `base` | Now |
|---|---|---|
| A method's insertion, for a call, a splat, `applicable`; the set by itself, inside a type, a phantom type, a tuple, a union, a `Type{…}`, two levels deep; two sets in a signature; through a set above | wrong | records the pair on each edge it leaves (`record_kept_edges`) |
| A membership's replay of a call that the method met *in part* before (`Union{X,D2}` against `Z`, once `D2` joins `Z`) | wrong | compares what the method meets before and after (`replay_matched_before`) |
| An image's code validated in a session that has the method: the package with the method, the one with the code, the one with the member, in every order | wrong in 4 orders | the validation records the pairs as the insertion does (`late_absences`) |
| A lookup made after the method (inference, `invoke`, a dynamic call) | right: it records its drops (compiler §4.8) | the same |
| The call site's and the method cache's entries | right: they are for concrete types, or end with their entry | the same |

**The choice: the edge remembers (direction B).** Counted on all insertions of each program (`counts.log`; `count.sh`, `probes/count.patch`):

| | Insertions | Calls at a set they leave | A: each set as `Any`, code ended | B: pairs recorded, nothing ended |
|---|---|---|---|---|
| Upstream's session, product | 77,838 | 9,508 | 505 | 1 |
| The same under `all` | 77,838 | 7,599 | 57 | 1 |
| The library and the ports | 10,895 | 1,079 | 2 | 0 |
| Random programs 1 to 5 | 4,271 | 679 | 15 | 15 |

- A ends 505 calls' code in a session where one could ever change. B ends none before the membership.
- B needs no new kind of edge: a lookup made after the method records the same absence pair. The insertion records what that lookup would (`late_method_cells`).
- What it costs in space: 11 to 14 pairs in a session, on 1 or 2 pieces of code, 176 to 224 bytes (`pairs.log`).
- A's merit is that it needs no record. An engine that checks a program once, as the bounds check (`sets_widened`), pays nothing for the wider "yes" and may keep it.

**What it costs in time** (`deftime-real.log`: 1,000 definitions, instructions each, against `base`).

| | Product | `all` |
|---|---|---|
| A definition | −0.43 % | −0.42 % |
| A membership | −2.3 % | −2.3 % |
| A definition that records pairs: the gap itself | **+3.5 %** (0.07 M) | −0.3 % |
| The membership that then ends the code | +0.6 % | −1.9 % |

The one in bold is over the 2 % the brief allows. It is the repair's own work, and arises only for a method defined before its type joins. With 20 callers for each method it was +19 % (`deftime-many.log`, an earlier build).

**The random programs** (`late.jl`, `late.sh`). A program has sets, types, functions called at sets in 11 shapes, and a random order of definitions, memberships and calls; over images, five packages in six orders. Each answer is compared with the same call compiled new.

| | `base` (`late-base-t3.log`) | Here (`late-late-final.log`) |
|---|---|---|
| Sessions, product | 19 of 200 stale | 0 of 500 |
| Images, product | 28 of 96 | 0 of 600 |
| Sessions; images, `all` | 0 of 200; 0 of 96 | 0 of 500; 0 of 600 |

Under `all` the random programs do not show the fault. Gate n363 does, in 4 rows, all over images (`gates-base-all.log`; 68 rows in the product setting, `gates-base.log`).

**What they also found, older and not repaired.**
- 968: a set does not meet a tuple type that is not concrete. The lookup itself answers wrong, new code as well as old: a `MethodError` or the fallback. In 104 of 1,100 product programs; none under `all`.
- A crash of `jl_subtype_env` at a value known as `All{X,Y}`: 5 of 600 runs over images at the seeds 1 to 100, the same 5 on `base` (`late-late-t4.log`). The kind of 622. None at the final run's seeds.
- `applicable(f, h.x)`, where only a constant-propagated call knows the field's type, does not follow a later method. v1.13.2 answers wrong with 1 to 5 methods before. `base` is right with these, and wrong under `all` with none before (`applicable.log`, `probes/applicable.jl`).

**Two faults of the first version, found by the loads and repaired here.**
- The validation of an image gave the pairs in a tuple with its answer. The tuple was boxed for every edge: `using REPL` +4 %, `using TraitWorld` +5.4 %, all ports +7.5 % (`cost-boxed.log`). The pairs lie beside the answer now. A closure compiled at each set gave upstream's session 2 more pieces. It is a loop now.
- 11 more pairs cost each membership 11 more intersections: all ports +2 %. Most were of members that no type is both of, but stood as "any type under `Tridiagonal`", which the test by names passed on. The test now takes a bound too (`pair_of_another`). It passes `base`'s own pairs as well, so a load and a membership are cheaper than on `base`.

# 2. 1060: what a dynamic call costs plain code

**Where the instructions went.** One call at a site that its cache answers, stepped through one instruction at a time (`step.sh`, `step.log`): v1.13.2 150, `base` 191, here 152 (150 before the analyzer's changes, whose build the table counts).

| Ours on the path, product | `base` | Here | The rule that needs it |
|---|---|---|---|
| The entry of the policy: the address and the policy passed on, a jump, both stored | 5 | 0 | compiler §2.4: a call from plain code reaches plain code. Each entry has a copy of the path |
| The dispatch profiler: two tests of its switch, a timer, their joins | 9 | 3 | a tool's; one test |
| Is the entry a leaf's? | 2 | 0 | finding 1048: a site holds wider entries; asked only where the types are not those of the signature |
| The policy cached in the method's instance, decoded | 13 | 3 | compiler §2.3: a method may have a policy of its own |
| The policy of the code, composed and compared | 9 | 3 | compiler §2.3: an instance may have code of each policy |
| The larger frame: registers saved and read again | 3 | 0 | none |
| Together | 41 | 9 | |
| Taken off v1.13.2's own: the four slots are computed one by one as they are asked | | −9 | |

- All that is rare is in `apply_generic_rare`, out of the frame: a miss, code to compile, a policy not read yet, the profiler, the build mode of the compiler's image. There is no new state and no new rule.
- What stays, 9 instructions, is one test each. The two policy tests need compiler §2.3 and §2.4.
- The profiler's test could go too, if the profiler emptied the sites' cache while it runs. Not done: it would change what the profiler measures.

**What it gives.**

| Instructions a call | v1.13.2 | `base` | Here | Log |
|---|---|---|---|---|
| The mixed call; under `all` | 241.4 | 282.5; 297.7 | **243.5; 252.6** | `dyncall-final.log` |
| 600 sites, one argument; under `all` | 241.6 | 290.5; 308.1 | **248.3; 264.7** | `sitecall-final.log` |
| 600 sites, `x + y`; under `all` | 231.9 | 280.2; 310.5 | **239.3; 259.4** | the same |

Over many sites a call also passes slots that others hold. Refusing such a slot takes 2 instructions more than in v1.13.2, since a wider entry may take a call of another number of arguments. So the average over sites is +3 % of v1.13.2.

Times to v1.13.2, geometric means (`final-geo.log`, `final-sum.log`, `progs.sh`):

| Programs | `base` | Here | `all`, here to `base` |
|---|---|---|---|
| small, boxed (11) | 1.118 | **1.005** | 0.858 |
| small, a global that is no constant (11) | 1.090 | **1.008** | 0.856 |
| small, `Vector{Any}` and shapes (6) | 1.146 | 1.086 | 0.805 |
| DataFrames and solvers, boxed (7) | 1.075 | **1.020** | 0.899 |
| small, typed (11) | 0.992 | 0.979 | 0.946 |
| solves (12); `ODEProblem`, `init` (2) | 1.021; 1.066 | 1.022; 1.059 | 0.984; 0.976 |

- Slower than v1.13.2 in instructions still: a tree of `Dict`s +14 % (`base` +32 %), a field of an abstract type +4.7 % (+18 %), `show` +3.9 % (+4.0 %) (`plaincount-long.log`, `plaincount.log`). `init`'s +6 % is no dynamic call. None was looked into: the user's priority is the next section.

# 3. A function barrier

The advice "put it in a function" must go on working: one dynamic call from code that does not know the type into a function that then runs specialised costs one dispatch, and the function runs as in v1.13.2. 20 functions behind a barrier (`barrier.sh`, `probes/barrier.jl`, `barrier-final.log`): loops over vectors, matrices, `Dict`s, strings, structs, a type of the session's own, columns, `Union{Missing,Float64}`; `sum`, `sort`, `map`, broadcast, comprehensions; a closure, a type and a keyword passed through.

- **It holds, product and `all`.** Each round has 1 dynamic call, or 3 where the caller itself takes two values out of an `Any` first. `map` and `sum` called with a function that the caller does not know have 5 and 4, in v1.13.2 not counted.
- **The function's code** takes v1.13.2's instructions an element: −0.09 to +0.12 of an instruction in the product setting, −0.14 to +0.37 under `all`, where `sort` takes 103 and `strings` 54.
- **The call** costs v1.13.2's instructions in the product setting (0 to 15 more), and 2 to 38 more under `all`. Where the caller takes two values out first, it costs less than half of v1.13.2's.
- **One case has more dispatches under `all`:** a function that is only passed on. `k(f, v) = sum(f, v)` behind a barrier makes 6 dynamic calls a round, 4 in the product setting: `sum` and `mapreduce` are dispatched, which the product setting inlines. The cost is per round (1,817 against 1,227 instructions; v1.13.2 5,346), not per element. This is 1045's case, and `k(f::F, v) where {F}` is its known answer.

# Choices (mine)

- **B, not A**, for 1018: by the counts above.
- **A replay compares the meet before and after**, instead of asking whether there was one.
- **968, the crash at `All{X,Y}` and `applicable`'s edge are not repaired:** older, and none is this rule.
- **No copy of the path for facts mode alone:** the four entries share one source, inlined with its policy known.

# How to run

Every script's head says how. `common.sh` holds the trees and the arms (`plain`, `base`, `late`). Build: `build.sh` from the login node. Gates: `gates.sh n363 n364`. Random programs: `late.sh 500 100`. Oracles: `oracles.sh`.
