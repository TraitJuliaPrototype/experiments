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
