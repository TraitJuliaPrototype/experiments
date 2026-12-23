# b5: a probe of the build that consumes the bounds check's verdict (move 5; E-921 to E-923)

The design it serves: `writeup/plans/2026-12-23-build-on-the-verdict.md` (branch `b5-design`). Thrown away afterwards.

## The kill criterion, stated before the first run

**The proposed build:** infer each instance once, a call at a trait's value typed by its declaration and not split; a worklist
finds the types that reach each place (the flow the present build reads, §7.6), and infers a call's target at each of them once; no caller is inferred again.

- **K1, "infer once" is wrong:** a member or an instance the present closed build generates, that runs, and that the one pass cannot
  reach without inferring a caller again.
- **K2, the verdict is no premise for 0 errors:** more than one in ten of the calls into Julia's own code that passed entries of the two cores
  make at concrete types (the engine's obligations) do not build with 0 errors on their own.
- **K3, the count is no count:** the types made in reachable code, met with the memberships (the review's §5.4, as Rust collects), give more than
  twice the members the flow gives; then the count needs the flow, and with it a reading of every body.

Each is reported whatever it says. K1 or K2 met: the design changes; it is not repaired at the case.

*The text above is as committed before the first run. Everything below came after.*

## The answer

| Criterion | Said | On what |
|---|---|---|
| K1, infer once | **met** by the design as stated above; **not met** within the premise after one rule was added (the opening rule, below); **met again** on `csvdf`, which is outside the premise | `ode-r2`, `ode-open2`, `csvdf-open2` |
| K2, more than one in ten obligations do not build | **not met**: 0 of 40. But the written probe shows the premise false in general: 11 of 28 passed entries do not build | `obligations-r1`, `gaps-r1` |
| K3, types made give more than twice the members | **met**: 22 against 5, 16 against 2, 15 against 2 | `table-r1`, `ode-r2` |

## What is compared

- **Builds:** julia c7ca8b0cfd (`next`), TraitWorld b67e710, TraitTables e1ec1f4, TraitDifferentialEquations 21797a5. One run each, compute nodes, 4 cores. The bounds engine on.
- **Setting:** everything runs in a session, by the steps of `closed_check` (`Compiler/src/typeinfer.jl`). **No binary was built with the proposal.** "Errors" are the verifier's, without the two kinds a build allows.
- **The present build** (`present` in `onepass.jl`): rounds, members by use, splits in inference.
- **The one pass** (`onepass`): no split at a set. A worklist reads the present build's flow tables, finds the types that reach each open call's arguments, looks up the method at each combination and infers it once. A result flows to the call's place. No caller is inferred again. The probe patches the compiler's functions in its own session only.
- **It reads optimized code** for its flows, as the present build does.
- "Instances": what each would generate. "Code instances inferred": the work of inference.

**The opening rule** (`B5_OPEN=1`), added after `ode-r2` met K1. A call is not inferred at a type that hides a member's form: a record's family (`CoreProblem{Float64,F} where F<:…`), a wrapper's family (`Compiled{<:X}`), or `Any` in code that is not Julia's. The call stays open, and the count answers it at each counted type.

## E-921, one pass against the present build

| Program | Run | Present: rounds, instances, code instances inferred | One pass: the same without rounds | Present build only (at methods never reached) | Members missed | Open calls without an answer |
|---|---|---|---|---|---|---|
| 11 callback programs (`callback.jl`) | `callback-r2`, `callback-open2` | `later`: 3, —, 173 | `later`: 168; 2 to 6 instances more | 0 | 0 | 0 |
| table | `table-open2` | 1, 295, 3,532 | 311, 3,554 | 0 | 0 | 1 of 7, dead code |
| ODE, no opening rule | `ode-r2` | 4, 321, 7,995 | **7,822, 30,714** | **33 (4)** | 2 | 408 of 584 (400 none, 6 no method, 2 past the bound) |
| ODE, opening rule | `ode-open2` | 4, 321, 7,995 (7,402 392 125 76) | 375, 4,588 | 0 | 0 | 21 of 71: 19 dead, **2 not** |
| csvdf, opening rule | `csvdf-open2` | 3, 4,258, 45,224 (20,397 16,981 7,846) | **40,346, 93,229** | **271 (151)** | 0 | 64 of 143 distinct (53 past the bound, 11 none) |

- **Warm times** (second run in one process): ODE 2.91 s against 1.18 s and 0.09 s of count (`ode-warm`); table 0.81 s against 0.73 s and 0.03 s (`table-warm`). The ODE's whole trimmed object takes 89 s (`../oracle-runs/ne10-full/mbuilds.txt`).
- **What the rounds cost:** rounds 2 to 4 of the ODE infer 593 of 7,995 code instances (7 %). On `csvdf` it is 24,827 of 45,224 (55 %).
- **The ODE's two unanswered calls** are `solve_ode`'s `with_problem(Any, ODEProblem, Any, Any, Any, Any)`: 8,712 combinations. Its helpers declare no result, so the correlation of the arguments is lost.
- **csvdf** is mostly plain code with containers of `Any`. Its calls at `Any` reach about 3,900 to 4,200 types each. The present build infers such a callee at `Any` once; the opening rule forbids it, and that is the wrong choice in plain code.
- **Growing types** (`grow-r1`): `s = wrap(s)` in a loop, right code. Present build: 17 rounds, 58.3 s, 1 error. The one pass was stopped by the probe at 40 steps. It does not end by itself.
- **Members by types made** (`tablemade-r1`): the run did not end in 10 minutes. I stopped it.

**Corrections to the probe after its first runs,** each an artefact of the probe and not of the design:
- `callback-r1` missed `Named{Float64}`: a result was placed at the caller's narrower type. It now has the callee's own place. The session's split over a first few members was also still on.
- `csvdf-open1` missed 48 columns: the probe did not count members that are type values (`CellType`'s). The present build reads them from the memberships; so does the probe now (`csvdf-open2`). The other programs give the same counts after this change (`ode-open3`, `table-open3`, `callback-open3`).

## E-922, what a passed entry rests on in Julia's code

- **The two cores** (`obligations-r1`, again `-r2`): the passed entries' distinct obligations on Julia's code at concrete types build with 0 errors, 25 of 25 (TableCore) and 15 of 15 (ODECore).
- **The passed entries themselves at `Float64`:** TableCore 12 of 12 build with 0 errors. ODECore 53 of 80; **27 were not asked** (a box or an open type in the signature).
- **31 written entries over Julia's code** (`gaps-r1`): 28 pass, and **11 of the 28 do not build**: `abs.`-like map over `Vector{Any}`, `sort`, `==`, `hash`, `join`, a `Dict{Any}`, `sprint(showerror, e)`, `readlines(path)`, `show` of a struct with an `Any` field, broadcasting, `run(cmd)`.
- **The one pass on those 11** (`gapsone-r1`, opening rule): 7 have every call answered. `anyabs`, `hashany`, `broadcastany` and `runcmd` do not; part of what is left computes a type at run time (`similar(a, T)`). `runcmd` grows from 259 to 1,087 instances.

## E-923, the entries of the two cores that do not pass, by cause

`python3 classify.py logs/obligations-r1.log`, output `logs/classify-r1.log`. TableCore 5 not yet and 4 refused, ODECore 67 and 7. An entry counts under each of its causes; "alone" has no other cause. The classes are regular expressions over the engine's messages: a first sorting, not a reading of each entry.

| Cause | TableCore (alone) | ODECore (alone) | Kind |
|---|---|---|---|
| S1 a container function of Base undeclared in the variable's terms | 2 (1) | 42 (13) | unfinished |
| S2 `convert` into a typed field, `getproperty` | 1 (0) | 36 (1) | unfinished |
| S3 numbers and text of an open value | 4 (3) | 1 (1) | unfinished |
| E1 no check signature for a contract's bare operation | — | 8 (8) | unfinished |
| E2 too many methods or arms | — | 33 (0) | unfinished |
| E3 another package's check not run or not kept | 2 (0) | 18 (0) | unfinished |
| **D1 a member's form handed on** (`compiled_for(x)`) | 4 (3) | 12 (0) | **the rule** |
| **D2 the package's function given to another owner's function** (also holds "a callee that holds a stand-in", which the messages do not separate) | — | 27 (0) | **the rule** |
| P1 helper methods chosen by type, none for some type | — | 40 (4) | the port, or the rule |
| P2 a test whose result is no `Bool` | — | 12 (0) | the port |
| P3 another package's undeclared function | — | 16 (3) | the port |

## Findings

- **567, a passed entry need not build.** The verdict records an obligation on Julia's code and does not ask whether that code dispatches at run time. 11 of 28 written entries (`gaps-r1`). None in the two cores.
- **568, a member's form handed on is refused by the engine, and breaks "infer once".** `compiled_for(x)`, the design's own function barrier (traits §7.4), is one cause of 16 of the 83 entries that do not pass (E-923), and the whole of K1 on the ODE (`ode-r2`).
- **569, types made, met with the memberships, is no count.** It gives 22 columns for 5 and 16 callbacks for 2. The members need the flow.
- **570, what a count by flow has no answer for:** a type that grows in a loop (`grow-r1`; the present build refuses it too, after 58 s); a call with several arguments of no known type (`ode-open2`, `csvdf-open2`); a type computed at run time (`gapsone-r1`).
- **571, `@info` is refused falsely.** The engine reports no method `shouldlog(::Nothing, …)`; the entry builds with 0 errors (`gaps-r1`, `logs`).

## Not checked

- No binary was built or run with the proposal; its run-time speed and code size are not known.
- That the flows are complete: a callback given to C, a task, a finalizer. The one pass does not follow a finalizer (28 such calls left, `csvdf-open2`). The entry with `@sync` in `gaps.jl` is empty, so it shows nothing about `@sync`.
- Plain `juliac --trim` was not measured anew.
- The 27 passed ODECore entries at a box, and the obligations on other owners' code or at open types.

## How to run

`cd` to the workspace, then `[B5_OPEN=1] tools-local/onnode.sh -c 4 -m 32G -t 30:00 -- bash wt/b5-exp/implementation/b5/run.sh <script.jl> <label>`. `csvdf.jl` also takes `ENVSRC=$PWD/forks/env_forks ENVN=-forks`. `WARM=1` runs a comparison twice.

| Script | What it does |
|---|---|
| `onepass.jl` | the probe: `present`, `onepass`, `compare` |
| `callback.jl`, `table.jl`, `ode.jl`, `csvdf.jl`, `grow.jl`, `tablemade.jl` | E-921 |
| `obligations.jl`, `gaps.jl`, `gapsone.jl` | E-922 |
| `classify.py` | E-923 |
