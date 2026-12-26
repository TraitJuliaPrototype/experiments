# late (E-1007): a method that comes before its member, and the price of a dynamic call in plain code

Finding 1018 repaired, with a second hole in the same rule. Finding 1060: the path of a dynamic call has v1.13.2's length again.

**Builds.** `base`: julia `sites` 52cd2771f3 (`wt/sites-julia`, read only). The stage: branch `late` of julia, **@HEAD@**: part 1 is 8a1f563930, part 2 is 17a9383338, @HEAD@ takes a cost off part 1 and names roots for the analyzer. `next` 66b587267b (stages mem, cycle, switch, memr part A) is merged between the parts, so the later logs hold those stages too. TraitWorld 60ffa2a is not changed. v1.13.2: `julia-vanilla`. A log's first line names its build. `all` is `--compile-by-facts=all`; "product" is without it. Logs without a directory are in `logs/`. The machine was shared with two other builders.

# What holds at hand-in

@TABLE@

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
- What it costs in space: 8 to 14 pairs in an image's session, 176 to 224 bytes (`pairs.log`).
- A's merit is that it needs no record. An engine that checks a program once, as the bounds check (`sets_widened`), pays nothing for the wider "yes" and may keep it.

**What it costs in time** (`deftime-real.log`: 1,000 definitions, instructions each; `deftime.sh`).

| | Product | `all` |
|---|---|---|
| A definition | +0.15 % | −0.07 % |
| A membership | +1.70 % | +1.60 % |
| A definition that records pairs: the gap itself | **+7.3 %** (0.14 M) | −0.16 % |
| The membership that then ends the code | **+2.6 %** | +1.2 % |

The two in bold are over the 2 % the brief allows. They are the repair's own work, and arise only for a method defined before its type joins. With 20 callers for each method the first is +19 %, the second +3.3 % (`deftime-many.log`).

**The random programs** (`late.jl`, `late.sh`). A program has sets, types, functions called at sets in 11 shapes, and a random order of definitions, memberships and calls; over images, five packages in six orders. Each answer is compared with the same call compiled new.

| | `base` (`late-base-t3.log`) | Here (`late-late-t4.log`, `late-late-t5.log`, `late-late-final.log`) |
|---|---|---|
| Sessions, product | 19 of 200 stale | @S1@ |
| Images, product | 28 of 96 | @S2@ |
| Sessions; images, `all` | 0 of 200; 0 of 96 | @S3@ |

Under `all` the random programs do not show the fault. Gate n363 does, in 5 rows, 4 of them over images (`gates-base-all.log`; 68 rows in the product setting, `gates-base.log`).

**What they also found, older and not repaired.**
- 968: a set does not meet a tuple type that is not concrete. The lookup itself answers wrong, new code as well as old: a `MethodError` or the fallback. In @N968@ product programs; none under `all`.
- A crash of `jl_subtype_env` at a value known as `All{X,Y}` (image seeds 25 and 54, 5 of 600 runs), the same 5 on `base`. The kind of 622.
- `applicable(f, h.x)`, where only a constant-propagated call knows the field's type, does not follow a later method. v1.13.2 answers wrong with 1 to 5 methods before. `base` is right with these, and wrong under `all` with none before (`applicable.log`, `probes/applicable.jl`).

**A fault of the first version, found by the loads and repaired here.** The validation of an image gave the pairs in a tuple with its answer. The tuple was boxed for every edge: `using REPL` +4 %, `using TraitWorld` +5.4 %, all ports +7.5 % (`start-final.log`, `cost-boxed.log`). The pairs lie beside the answer now. A second one, a closure compiled at each set, gave upstream's session 2 more pieces (`sessions-upstream-final.log`).

# 2. 1060: what a dynamic call costs plain code

**Where the instructions went.** One call at a site that its cache answers, stepped through one instruction at a time (`step.sh`, `step.log`): v1.13.2 150, `base` 191, here 150.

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
| The mixed call; under `all` | 241.1 | 282.4; 303.7 | **241.4; 256.5** | `dyncall-final.log` |
| 600 sites, one argument | 243.9 and 242.4 | 289.3 and 288.5 | **@SC1@** | `sitecall-final.log` |
| 600 sites, `x + y` | 232.0 and 232.7 | 278.4 and 277.7 | **@SC2@** | the same |

Over many sites a call also passes slots that others hold. Refusing such a slot takes 2 instructions more than in v1.13.2, since a wider entry may take a call of another number of arguments.

Times to v1.13.2, geometric means (`final-geo.log`, `final-sum.log`, `progs.sh`):

| Programs | `base` | Here | `all`, here to `base` |
|---|---|---|---|
| small, boxed (11) | 1.126 | **1.012** | 0.919 |
| small, a global that is no constant (11) | 1.078 | **1.013** | 0.921 |
| small, `Vector{Any}` and shapes (6) | 1.144 | **1.018** | 0.857 |
| DataFrames and solvers, boxed (7) | 1.077 | **1.009** | 0.922 |
| small, typed (11) | 1.013 | 0.999 | 0.972 |
| solves (12); `ODEProblem`, `init` (2) | 1.020; 1.071 | 1.020; 1.065 | 0.980; 0.992 |

- Not reached: a walk through a tree of `Dict`s takes +10.8 % instructions of v1.13.2 (`base` +32.8 %, `plaincount-v1132.log`). `init`'s +6 % is no dynamic call. Neither was looked into: the priority was changed to the next section.

# 3. A function barrier

The advice "put it in a function" must go on working: one dynamic call from code that does not know the type into a function that then runs specialised costs one dispatch, and the function runs as in v1.13.2. 20 functions behind a barrier (`barrier.sh`, `probes/barrier.jl`, `barrier-final.log`): loops over vectors, matrices, `Dict`s, strings, structs, a type of the session's own, columns, `Union{Missing,Float64}`; `sum`, `sort`, `map`, broadcast, comprehensions; a closure, a type and a keyword passed through.

- **It holds, product and `all`.** Each round has 1 dynamic call, or 3 where the caller itself takes two values out of an `Any` first.
- **The function's code** takes v1.13.2's instructions an element: @BAR@
- **The call** costs v1.13.2's instructions in the product setting (`loop`: 214.9 against 217.1) and 10 to 15 more under `all`.
- **One case has more dispatches under `all`:** a function that is only passed on. `k(f, v) = sum(f, v)` behind a barrier makes 6 dynamic calls a round, 4 in the product setting: `sum` and `mapreduce` are dispatched, which the product setting inlines. The cost is per round (1,815 against 1,213 instructions; v1.13.2 5,349), not per element. This is 1045's case, and `k(f::F, v) where {F}` is its known answer.

# Choices (mine)

- **B, not A**, for 1018: by the counts above.
- **A replay compares the meet before and after**, instead of asking whether there was one.
- **968, the crash at `All{X,Y}` and `applicable`'s edge are not repaired:** older, and none is this rule.
- **No copy of the path for facts mode alone:** the four entries share one source, inlined with its policy known.

# How to run

Every script's head says how. `common.sh` holds the trees and the arms (`plain`, `base`, `late`). Build: `build.sh` from the login node. Gates: `gates.sh n363 n364`. Random programs: `late.sh 500 100`. Oracles: `oracles.sh`.
