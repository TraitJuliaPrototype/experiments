# W-195b: the oracle tool's fixes after its review (E-670)

The review of W-195a (`writeup/reviews/2026-12-19-w195a.md`, §2 blocking, §3 recommended) found the oracle tool
(`../../tools/oracles/`) in places false to its README. This stage fixes them. It changes no rule of the design, no
code of Julia or the library.

Heads of the run: julia `next` d5d6167518 (`julia-next`), TraitWorld `unified` 47e4f2b, vanilla 45b6d15e34, experiments
`w195b`; csp14c01, QoS standby; one run each.

## What changed, by finding

| Finding | Change |
|---|---|
| F3 | `oracles.sh` runs every gate in force and every stage gate from the tree under review (`$U/gates`, `$U/gates/stage_gates.txt`), with that tree's stub library. n72, n74 and n79 take the workspace from `TW_ROOT` (which `oracles.sh` exports) and fall back to their own path; n72 makes its environment from `w134/env_demo` with `w159/mkenv.py` as n74 does (`w159/envs/H/demo` is not in git). README: "What runs where". |
| F4 | `lim.sh` (now `lim.py`, started by `lim.sh`) reads memory every 0.1 s and walks the process tree below the command through `/proc/<pid>/task/*/children`; at a limit it kills the whole tree (TERM, 3 s, KILL; every process seen during the run too). README: how it holds the limits, what it does not hold, the runs that carry limits of their own (the trimmed builds' watchdog, the guard of gates n119 to n121). |
| F5 | Each `.done` records the heads it ran on; an oracle whose heads differ runs again; `verdict.py` prints each verdict's heads and marks a verdict whose heads differ from the run's. |
| F2 | The record oracle's verdict line carries `NOT READ (code of a package image: <n> invokes)`; the README and E-632 state that PASS means no line in code this session made. |
| F7 | `recordcode.jl` excuses kind 3 (an operation's call) only. The full run's 703 lines are the same (below), so the code is changed and the README says so. 299's expression in `known.txt`: a `settled` line must carry `/undecided`. E-373's two NetworkDynamics exceptions are anchored in `known.txt` (closed issue 119 in `attic/writeup/record/issues-closed.md`; `ndport/README.md` and `HISTORY.md`). |
| F6 | The corpus and the gates are groups of their own; `PAR=8` in a job of 16 cores or more; the oracle `sagc` runs `w163/sagc.sh` over the changed `src/*.c` where the julia tree differs from its merge base with `next` (`SAGC_BASE`, `SAGC_TOOL`). |
| F9 | `probes/p309_type_union.jl` is `probes/p308b_type_union.jl`, the fixed set's case `w195a-p308b`. |

Not done: a mode of the matrix that loads the packages under test from source (F2, optional).

## The runs

| Run | Result | Log |
|---|---|---|
| `lim.sh` 1: an allocating Julia, limit 2 GB | killed at the memory limit at **2,205 MB** (the review's `lim.sh`: 10,376 MB); limit 8 GB: 8,411 MB | `logs/limtest.log` §1, §1b |
| `lim.sh` 2: two children of a shell, 8 s | killed at the time limit; 0 survivors | `logs/limtest.log` §2 |
| `lim.sh` 3: a child in a session of its own (`setsid`), 8 s; and a grandchild | killed at the time limit; 0 survivors of each (the review's `lim.sh`: still running) | `logs/limtest.log` §3, §3b |
| `lim.sh` 4: a `setsid` child Julia holding 3 GB, limit 2 GB, 40 s | counted and killed at the memory limit, 2,433 MB; 0 survivors (the review's: not counted) | `logs/limtest.log` §4 |
| `lim.sh` 5: a command that exits by itself | its status (3) and the `LIMIT: peak` line | `logs/limtest.log` §5 |
| restart, step 1: the record oracle on eleven cases, a job of 1 minute, cut | no `record.done` | `logs/job-restart1.out`, `logs/rr-restart/` |
| restart, step 2: the same command again | KNOWN(299, 308), 222 lines as the review's clean run; `record.done` carries `julia d5d6167518 TraitWorld 47e4f2b experiments a4cbad1e+dirty` | `logs/job-restart2.out` |
| restart, step 3: the same `OUT` with `julia-vanilla` | the record oracle runs again (33 s); `record.done` and `heads.txt` carry vanilla's heads (`julia 45b6d15e34 … experiments bb5af105`); FAIL: vanilla records nothing | `logs/job-restart3.out`, `logs/rr-restart/{record.done,heads.txt,summary.md}` |
| the full matrix on `next` | 641 s on 16 cores; verdicts below | `runs/full-next/` (`summary.md`, `verdicts.txt`, `run.log`) |
| `sagc` with `SAGC_BASE=45b6d15e34` (vanilla), all changed files | PASS: 17 files, 0 findings, 259 s (as `w163/README.md`'s head: 0) | `runs/sagc-test/` (`sagc.counts`, `sagc.findings`) |

**Against the stage W-195a's `full2-next`** (`../w195a/runs/full2-next/`; `runs/full-next/compare.txt`, from `compare.py`):

| Oracle | `full-next` | `full2-next` | Difference |
|---|---|---|---|
| corpus | KNOWN(C-184, T-193, T-195, T-200), 98 of 103 | the same | none |
| gates | KNOWN(289), 165 passed, 1 failed (n75) | the same | none. All 166 run from `wt/w195b-exp` (`gates.list`); n72, n74, n79, n119 to n121 PASS |
| lib | KNOWN(309), 25 of 26 | the same | none |
| suites | KNOWN(E-373) | the same | none |
| mbuilds | PASS, 4 builds, 0 errors, outputs and PNGs equal | the same | none |
| base | KNOWN(304) | the same | none |
| scan | KNOWN(301, E-615), 4 items | the same | none |
| record | KNOWN(299, 308), 703 lines; invokes not read 31,978; operation 710 | 703 lines; not read 32,926; operation 710 | the same lines, with kind 2 no longer excused (the lines compare equal after `compare.py` drops the statement numbers, which move 2 in `Compiler.#abstract_call_gf_by_type#158` between julia b56b254372 and d5d6167518, and the case's rename). The unread count differs by the build |
| sagc | PASS: skipped, no `src/*.c` differs from `next` | (not an oracle) | new |

Times: `full-next` 641 s against 535 s: the suites (302 s, against 178 s) and then the trimmed builds (339 s) are one
group and set it; the gates take 287 s with `PAR=8` (441 s with `PAR=4`), the corpus 103 s. A group of its own for the
builds would bring the run to about the gates' time.
