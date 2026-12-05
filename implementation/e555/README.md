# E-555: the store across sessions (W-178)

The registry row: [`writeup/record/experiments.md`](../../../writeup/record/experiments.md), E-555. The design: facts §12, compiler §9; [the plan](../../../attic/writeup/plans/2026-12-05-session-store.md) and [its review](../../../attic/writeup/reviews/2026-12-05-session-store.md).

## How to run

```
source env.sh
experiments/implementation/e555/run.sh precompile    # the environment's images under all, the store cleared
experiments/implementation/e555/run.sh first         # the REPL session with an empty store: it fills the store
experiments/implementation/e555/run.sh again 3       # the same session with the store (each run waits for the writer)
experiments/implementation/e555/run.sh off 2         # the store off: the control
experiments/implementation/e555/run.sh frames 3      # E-554's frames work, store off and on, interleaved
experiments/implementation/e555/run.sh empty 3       # an empty session's start, store off and on
experiments/implementation/e555/run.sh info          # the store's lists and images
```

The depot is `.julia-depot/agent-depots/e555` before the workspace's. The census of what is still compiled: `w169/profile.sh repl-up H trace` with `W169_STORE=1 W169_JFLAGS=--compile-by-facts=all LABEL=e555`, after two runs that fill the store (`w169/logs/e555/`).

## Results (2026-12-05, julia `next` e5cc147d17)

One thread, the machine's others' load 4.7 to 6.9 of 128 cores. Upstream CSV and DataFrames as they are, `forks/env_upstream`, under `--compile-by-facts=all`.

**The REPL session** (`logs/again.log`, `logs/off.log`; E-553's baselines in the same session and data):

| Setting | Wall | Start (REPL) | Compiling in the steps |
|---|---|---|---|
| plain Julia, vanilla v1.13.2 (E-553) | 13.84 s | 0.61 s | 15.5 s counted (E-554) |
| `all`, the store off | 8.39–8.57 s | 0.87–0.88 s | 10.25 s counted |
| `all`, the store filled | **2.89–3.07 s** | 0.56–0.59 s | 1.68 s counted |
| pandas 3.1.2 (E-553) | 0.59 s | — | — |

- The registered threshold (a second run above 4 s changes the design) is not reached.
- The exit with the store on: 0.21 s, against 0.09 s off (the roots' statements, the appended lists, the writer started).
- The first run filled the store: 25 lists, 390 statements, all compiled by the writer, none refused or failed, none naming `Main`; the writer's images took 22.3 s in all, after the session's exit (`logs/first.log`). That run itself took 141 s because the build had made the package images stale: not a measure.

**What is still compiled** with the store filled (the census, `w169/logs/e555/repl-up-H-trace-1.census`; each instance's own inference and code generation):

| Class | The store filled | `all` without the store (E-554) |
|---|---|---|
| own image | 229, 740 ms | 995, 3,041 ms |
| composition | 59, 203 ms | 322, 1,556 ms |
| julia | 411, 422 ms | 1,598, 1,667 ms |
| session | 94, 180 ms | 94, 173 ms |
| all | 793, 1,544 ms | 3,009, 6,437 ms |

Of the 1.54 s left: 0.63 s is outside the deep class (not stored by design), 0.23 s instances an image holds without machine code (PE-32), 0.18 s the session's own code.

**The frames work after the REPL session** (`logs/frames.log`; a table the REPL session did not read): the work 0.14–0.16 s with the store, 0.61–0.64 s without; the process 1.04–1.09 s against 1.45–1.50 s.

**An empty session** (`logs/empty.log`): 0.25 s with the store on and off, 169–186 MB.

**The checks:** the gates (101, the four store gates among them) and the 9 stage gates pass, the library's suite passes (`logs/gates.log`, `logs/suite.log`; with the store off, as `env.sh` sets it).

**What it does not model:** one machine, one environment, one session and its sequel; the store's lifetime across package updates (the list survives, the image is compiled again) is not exercised; the writer's CPU while a user works.
