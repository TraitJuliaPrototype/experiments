# mixed (E-998): packages compiled by facts, the session's own code plain

**The question.** Under `--compile-by-facts=all` a session of upstream's packages takes about half the time, and three of thirteen loosely typed programs run more than ten times slower ([E-993](../price/README.md)). Does a setting between the two keep the gain and lose the cost? The setting: code of a loaded package rests on facts, code written in the session (`Main`) is plain, and Base and the standard library follow the code that calls them.

**Build:** julia 0b4faef7e2 (`wt/price-julia`), with the trees of `../price`. No build of its own: `mixed.jl` is a prelude under `all`, which takes `Main` out and marks each package as it is loaded.

**What would decide,** taken from E-993: no program above twice plain Julia's steady time, and upstream's session no slower than under `all` beyond the noise.

## Results

**The thirteen programs** (steady time, least of 3 runs, against v1.13.2; `logs/tails.log`): none is above twice plain's time.

| Program | `all` / plain | mixed / plain | product / plain |
|---|---|---|---|
| `shapes` | 27.6 | 0.99 | 1.02 |
| `tree` | 18.3 | 1.30 | 1.28 |
| `map_any` | 28.3 | 1.07 | 1.08 |
| `show` | 1.38 | 1.06 | 1.06 |
| the other nine, the largest | 1.28 | 1.12 | 1.14 |

So `mixed` is where the product setting is; what is left over v1.13.2 (`tree` 1.3) is the product's own.

**The sessions** (the inputs after the start; medians of 5 by turns):

| Session | product | `all` | mixed | Log |
|---|---|---|---|---|
| upstream's (CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5) | 41.5 s | 22.7 s | 22.1 s | `logs/sessions-upstream.log` |
| the target session (the ports) | 2.96 s | 2.51 s | 2.74 s | `logs/sessions-target.log` |

- v1.13.2 takes 39.0 s for upstream's session, on another node (`../price/logs/prompt-upstream.log`).
- The target's runs scatter (product 2.62 to 4.60 s, mixed 2.59 to 3.11 s): no difference there is shown. Two of its steps stay slower than in the product setting, as under `all`: `histogram` 15 to 22 ms, `load` 18 to 23 ms.
- In upstream's session `6 plot again` goes from 65 to 109 ms and `6 more bins` from 39 to 86 ms.

## What it does not show

- It is a prelude, not a setting. Its start costs 0.16 s in the target session (0.44 to 0.61 s), which a built setting need not cost.
- All thirteen programs are code of the session. A package's own generic loop over a container of `Any` still pays the facts rule, as under `all` (finding 995). No program here measures that.
- The session's own code is ended by later definitions and loads as in plain Julia.
- The node was shared (load 80 to 96 of 128 in the target's runs and the programs, 29 at the end of upstream's). The arms ran by turns.

## How to run

`tails.sh` and `sessions.sh`, each with its command in its first lines.

# E-999: packages that consume what the session made

**The question** (the user, 2026-12-25): "does the new idea of plain+facts introduce unintuitive performance cliffs or recompilations of package code that consumes code coming from the session? E.g. boxed right hand sides". E-998's thirteen programs do not answer it: their loops are the session's own.

**How:** `Sink/` is a package as people write them; `boxed.jl` hands it, OrdinaryDiffEqTsit5 and DataFrames functions of the session in three forms (typed; a captured variable that is boxed; a global that is no constant), its values in a `Vector{Any}`, and its types. `solve.jl` tells a cost per solve from a cost per step. `again.jl` uses packages after each of 13 events in a session. Runs: 3 (small), 2 (real, again), 1 (solve), arms by turns or side by side on shared nodes. All answers agree in the four arms.

**Speed, against v1.13.2** (least of the later calls; `logs/boxed-small.log`, `logs/boxed-real.log`, `logs/solve.log`):

| What the package does | product | `all` | mixed |
|---|---|---|---|
| typed function, every use in `Sink` | 0.87 to 1.17 | 0.86 to 1.25 | 0.87 to 1.19 |
| boxed or global right-hand side, scalar or in place | 1.10 to 1.15 | 1.18 to 1.77 | 1.08 to 1.21 |
| the same, a vector out of place | 1.13 | 2.17 | 2.12 |
| `map` with a boxed or global function | 1.13 | 8.0 to 9.5 | **7.9 to 9.3** |
| `Vector{Any}`: `zip`, `map`, `enumerate` | 1.11 to 1.18 | 10.7 to 22.5 | **10.7 to 22.7** |
| an open function whose two methods are the session's | 1.16 | 37.6 | **37.3** |
| DataFrames `ByRow`, boxed or global | 1.09 | 7.4 to 8.6 | **7.4 to 8.8** |
| DataFrames, `combine` over a column of `Any` | 1.11 | 5.3 | **5.3** |
| DataFrames, the other uses | 1.05 to 1.31 | 1.20 to 1.99 | 1.10 to 1.96 |
| **a typed solve**, 84 to 791 steps in place | 1.01 to 1.03 | 1.45 to 1.70 | **1.41 to 1.68** |
| **a typed solve**, 308 to 30,243 steps of a scalar | 0.98 to 1.02 | 1.56 to 1.71 | **1.68 to 1.79** |

- **A typed solve loses per step, not only per solve.** The scalar problem takes 182 ns a step in v1.13.2 and 306 in mixed; `init` alone 15 and 34 µs. The right-hand side is as small as it can be, so this is the largest share the solver's own code can have. Which code of the solver it is was not looked at.
- **First calls go both ways.** `solve` with tolerances 0.23 s in v1.13.2 and 1.02 s in mixed; the first `combine` 1.00 and 0.20 s.

**Compiled again** (`logs/boxed-again.log`; ms of compiling at the next use):

| Event | v1.13.2 | product | `all` | mixed |
|---|---|---|---|---|
| CSV loaded: `combine` | 550 to 560 | 556 to 568 | 0 | 0 |
| CairoMakie loaded: `solve`, boxed `solve`, `combine` | 1,325 to 1,332 | 1,350 to 1,401 | 0 | 0 |
| a new `Shape` with its `area`: the package's loop over shapes | 14 | 14 | 0 | 0 |
| a helper of the right-hand side redefined: `combine` | 123 to 151 | 125 to 127 | 120 to 132 | 118 to 119 |
| the right-hand side redefined: `solve` | 4 | 4 | 4 | 4 |
| the other eight (a function, a type, `show`, `+`, `length`, `convert`, `==` … at the type) | 0 | 0 | 0 | 0 |

So nothing is compiled again that plain Julia would keep, and what loads end in plain Julia is kept. A load that ends the session's plain function itself, and with it the package's code that rests on it, did not occur here; by the rules it can.

**What it says.** Recompilation is no objection to the setting. Speed is: the session's untyped values meet the facts rule inside packages, where the user does not see it, and upstream's own solver loses with typed code.
