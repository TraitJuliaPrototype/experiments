# m391-review: probes of the review of stage m391 and of finding 494's fix (E-870 to E-874)

The review: `writeup/reviews/2026-12-23-m391.md`. Builds, by the names in the logs:

| Name | Tree | Commit |
|---|---|---|
| `vanilla` | `julia-vanilla` | v1.13.2 |
| `next` | `wt/m368-julia` | 0086605708 |
| `fix` | `wt/m391-julia` | c4733c5e97 |
| `m494` | `wt/m494-julia` | 4cb65fabec |
| `rfix` | `wt/m391r-julia` | the trials, branch `m391-review`. Logs up to 07:16 on 2026-12-23: the first three trials on c4733c5e97 (the commit b8cfc793e9). `*-final` logs: all trials, with m494 merged (the sources of a26a1c82de; the logs name the commit before it, with a `*`) |

TraitWorld: 4cdd2d5; from 07:00 on with the trial for finding 493 (branch `m391-review-tw`). All jobs on standby compute nodes, shared.

| ID | Script | Question | Logs |
|---|---|---|---|
| E-870 | `fuzz.sh`, `prog/fuzz.jl` | Random programs of tasks that yield, switch, migrate and use members, with no interrupt, single ones or forced ones: a wrong value, a hang, a count left? | `fuzz-*.log`; `fuzz-drift.log` sent no interrupts (its sender never ran) |
| E-871 | `exit2.sh`, `prog/exit2.{py,jl}` | The exit by a signal while thread 0 holds interrupts | `exit2*.log` |
| E-871 | `force.sh`, `prog/force.jl` | Quick Ctrl-C's while this task waits for another thread's inference | `force*.log` |
| E-872 | `repl.sh`, `prog/repl.py` | Ctrl-C at a real REPL: how long until the prompt, what is left | `repl-*.log` |
| E-873 | `prog/emitted.jl` | Does the table of JIT roots grow? | `emitted.log` (`next plain` was cut off) |
| E-874 | `chain.sh`, `prog/chain.jl` | Finding 494: chains of callers, several tasks, definitions beside | `chain*.log` |
| E-874 | `decl.sh` | Finding 493: the builder's `points.jl`, scenario `decl`, with the library's trial | `decl.log` |
| – | – | The library's tests on `fix`, with the trial for finding 493 | `tw-suite-fix.log` |
| – | `gates.sh` | Gates n203 to n206, n218 (new), n220 | `gates*.log` |

Run through `tools-local/onnode.sh`; the head of each script gives its settings.

Limits of the probes: `fuzz.jl`'s hook yields and switches tasks, which the library's own hook does only when it waits for another task's
check. `force.jl` crashes on plain Julia too (`force-plain.log`).
