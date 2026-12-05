# E-556: packages' precompile workloads off, the store across sessions in their place

**Question.** Could the PrecompileTools workloads that packages run while they precompile be off by default, with the store across sessions (W-178, facts §12) learning in their place what a session compiles? Registry row: [`writeup/record/experiments.md`](../../../writeup/record/experiments.md) E-556.

**Setting.** The REPL session of E-553 (`forks/scripts/session.jl`), upstream CSV and DataFrames as they are, under `--compile-by-facts=all`, the store on, julia `next` e5cc147d17, one thread. The environment `env/` is E-555's with a `LocalPreferences.toml` that turns the workloads off:

- `[PrecompileTools] precompile_workloads = false` (the global switch; PrecompileTools is in the project's extras so the preference is read);
- `precompile_workload = false` for CSV, DataFrames, Parsers, PrettyTables and StringManipulation as well.

The depot `.julia-depot/agent-depots/e556`, stacked before the workspace's. The control is E-555 (the same build, workloads on).

## How to run

E-555's script, pointed at this environment:

```
R=/p/projects/coen/julia-trait-bound
export E555_DEPOT=$R/.julia-depot/agent-depots/e556 E555_PROJECT=$R/experiments/implementation/e556/env \
       E555_LOGS=$R/experiments/implementation/e556/logs/without
bash $R/experiments/implementation/e555/run.sh precompile
bash $R/experiments/implementation/e555/run.sh first
bash $R/experiments/implementation/e555/run.sh again 3
bash $R/experiments/implementation/e555/run.sh off 2
```

What is still compiled with the store filled, by class: the w169 harness on the same environment (`W169_PROJECT`), two runs to fill the store, then a trace:

```
source $R/env.sh; cd $R/experiments/implementation/w169
LABEL=e556 W169_STORE=1 W169_JFLAGS=--compile-by-facts=all W169_PROJECT=$R/experiments/implementation/e556/env \
    bash profile.sh repl-up H trace 1
python3 tools/g2share.py logs/e556/repl-up-H-trace-1.census
```

## Results (2026-12-05, load 6.4–9.0 on 64 cores)

| | workloads on (E-555) | workloads off |
|---|---|---|
| precompile, 38 packages | 74 s | 39 s |
| `compiled/v1.13-facts` | 219 MB | 144 MB |
| the session, store off | 8.39–8.57 s | 32.5–32.7 s (compile 38.1–38.3 s) |
| the session, empty store (it fills the store) | 8.4 s | 34.1 s; the writer 33.8 s, 1,035 statements, 1,034 compiled |
| the session, store filled (3 runs) | 2.89–3.07 s (compile 1.62–1.75 s) | 7.31–7.58 s (compile 6.22–6.36 s) |
| plain Julia, vanilla v1.13.2 (E-553) | 13.84 s | |

Per package, precompile with workloads off: DataFrames 25.4 → 3.2 s, CSV 18.9 → 3.2 s, PrettyTables 16.2 → 3.2 s, Parsers 13.5 → 3.0 s.

**What the store does not recover** (`logs/e556/repl-up-H-trace-1.census`, the store filled, w169's REPL session):

| class | deep G2: instances, ms | not deep G2: instances, ms |
|---|---|---|
| the package's own image | 709, 716 | 231, 3,299 |
| Julia | 1,154, 899 | 53, 275 |
| a composition | 71, 214 | 23, 186 |
| the session | 94, 180 | 0, 0 |
| all | 2,028, 2,010 | 307, 3,761 |

- 3.3 s of the 5.8 s are the packages' own code compiled plainly, outside the deep class (`CSV._parse` 356 ms, DataFrames' join and combine 125–170 ms each, PrettyTables' rendering). The store records only the deep class (its frontier, facts §12), so this code has no home once the workloads are off: the workloads put it into the packages' images.
- 2.0 s are deep instances inferred in the session though the store holds lists for every package the session names (19 lists, 0.9k statements). With workloads on, the deep residue is about 0.9 s (E-555). Where the extra deep instances come from is not located yet.

**Outcome.** The threshold (a second run within 10 % of E-555's) is not met: 7.3–7.6 s against 2.9–3.1 s, and the first session (34 s) is past plain Julia's 13.84 s. The workloads stay on. The store recovers 25 s of the 32.6 s, so it does most of a workload's job; the gap is the class it excludes. The proposal that would close it: the store also keeps a package's own plain code, keyed by that package alone ([performance explorations](../../../writeup/record/performance-explorations.md) PE-37).

Logs: `logs/without/` (`precompile.log`, `first.log`, `again.log`, `off.log`); the census in `../w169/logs/e556/`.
