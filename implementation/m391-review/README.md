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

## Under load (E-892, `load/`)

The question: does the merged build come out whole when an interrupt lands anywhere, on a node with half its cores busy? `load/run.sh` runs `prog/fuzz.jl` with 60 single interrupts, 192 seeds, 32 processes at a time; a run that does not end in 140 s has its stacks taken and counts as a hang. "Whole": no count left, no task lost, later blocks and a later Ctrl-C work.

| Build | Whole | Hang | A refused value returned | Log |
|---|---|---|---|---|
| `next` 0086605708 | 0 | 68 | in 58 runs | `c-next.log` |
| m391 c4733c5e97 | 50 | 31 | in 2 runs | `c-fix.log` |
| merged, 7e60d4b42a | 132 | 26 | 0 | `c-rfix.log` |
| with 531's first fix, 7cb616fb47 | 157 | 3 | 0 | `d-rfix.log` |
| with 532, 2894fa5e8d | 155 | 1 | 0 | `e-rfix.log` |
| the head, 377500eb5a | 162 | 0 | 0 | `f-rfix.log` |

- `a.log`, `b1.log` to `b3.log`: the first runs. Jobs shared one library that each of them rewrote; not counted.
- **531.** An interrupt inside Base's `yield` leaves the running task in its thread's queue; every later `yield` of it throws. The wait for a check called `yield` in a loop and dropped what it threw. The first fix passed the error on; then any call raised "schedule: Task not runnable" while a check ran, the display of an error too (`d-rfix.log`: 12 of the 15 runs that end with "exit 1", by their output, which is not kept). Now the wait takes the running task out of its thread's queue first. Gate n225.
- **532.** No interrupt needed. A task that stays on its thread finds that thread's own tasks first in `yield`, itself among them. With such a task on every thread, a check whose task slept once was never resumed. The wait takes turns between the thread's queue and the shared one, and code in the compiler's world does not wait. Gate n228: passes 600 of 600, hangs 16 of 16 on `next` cbae4ae030 (`n228-repeat.log`).

**What is left is plain Julia's** (`plainfuzz.jl`, the same program with no trait; `plain.log`, 192 runs each):

| | All tasks end | Tasks that never end | Ends with the interrupt's error | Crash after a forced interrupt | Killed |
|---|---|---|---|---|---|
| v1.13.2 | 124 | 46 | 18 | 2 | 2 |
| the head | 170 | 18 | 2 | 2 | 0 |

"Forced": about five Ctrl-C within a second throw through every hold; Julia's own warning. Recorded under finding 491, not fixed.
