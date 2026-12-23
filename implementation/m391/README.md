# m391: what an interrupt (Ctrl-C) leaves behind (findings 391, 437, 490 to 494; E-845 to E-849)

Julia: branch `m391`, `c4733c5e97`: five commits on `next` `89d9f2c4a3`, then `next` `0086605708` (m424, m368) merged in. TraitWorld `4cdd2d5`, unchanged. Plain Julia: `45b6d15e34` (v1.13.2). Gates: n203 to n206. Written while the design documents are paused (`CLAUDE.md`): the findings are in §8, the rule choices in §9. The two defects were found by [`../w352b/`](../w352b/README.md) and `writeup/reviews/2026-12-22-w352b.md`.

In the tables, `next` is `0086605708` and `fix` is `c4733c5e97`. Every number names its log in `logs/`.

## 1. The defects

- **391, a wrong value for good.** An interrupt inside inference left the task's inference depth (`reentrant_timing`) raised. That task then drained no queue, so a member's check that inference had put off never ran, and the use returned the value it should refuse. After three leaked levels the task's inference was off.
- **437, a hang.** An interrupt during a member's check left `member_checks_running` raised. Every other task waited for that check for ever.
- **The two rests of the earlier remedies**, whose causes this stage had to find:

| Rest | Its cause |
|---|---|
| Processes that hang with every count at zero | **Leases of inference.** Inference that Julia code asks for (reflection, the library's check through `jl_call_in_typeinf_world`) holds no lock, so an interrupt was thrown inside it. The leases of its instances (`src/engine.cpp`) stayed, and every other thread waited for them. The library's own `InProgress` entry (TraitWorld `implement.jl`, `_CHECKED`) could stay in the same way. |
| One to three wrong values | **(a) The library's `catch`.** An interrupt thrown inside the hook landed in a `try … catch; nothing end` of TraitWorld's `check.jl`, which reads a throw as "nothing known". The check then passed, and the answer was kept. **(b) The JIT's tables.** An interrupted top-level block's code was emitted and never compiled. The JIT holds such code by the *address* of its CodeInstance and did not root it. After a collection, a later block at that address ran the interrupted block's code. Plain Julia does (b) too (§6). |

## 2. The rule

> **An interrupt is held from the first change of the compile queue's, inference's or the JIT's state, and of a package image's restore, until that state is whole again; it is thrown there, and nowhere in between.**

"Held" is Julia's own mechanism (`defer_signal`, `JL_SIGATOMIC_BEGIN`/`END`, `Base.sigatomic_begin`). A lock of the runtime holds already. What was missing: the holds ended before the state was whole, or did not exist.

- **The hold begins before the handler** (`JL_TRY`) and ends after it. A handler that runs without a hold can itself be interrupted, at any lock's release: this was 437.
- **Several quick Ctrl-C's force the interrupt through a hold** (Julia's own rule, about five within a second). The handlers then make the state whole. A forced interrupt is no answer: the member is unanswered, the notes stay in the list, the leases are ended, and the interrupt goes on to the user.
- **An exit by a signal waits for the hold too** (a precompile worker's Ctrl-C, SIGTERM), for 3 s at most.

### The states, and who restores them

| State | On `next`, when an interrupt is thrown | With the fix |
|---|---|---|
| The inference depth, `reentrant_timing` | Nobody: it was lowered after the lock's release, and the release throws | `INFERENCE_RESTORE()` before the release, on every way out of `jl_type_infer_policy` |
| `in_pure_callback`, the task's world, the query world, in the same function | Nobody, as above | The same |
| `member_checks_running` | The handler, unless a second interrupt was thrown inside it | The handler, under the hold (`member_queue_drain`, `member_hook_at_pair`) |
| A member's state "in progress" | The handler: kept as *failed* | Under the hold. A forced interrupt sets it back to unanswered |
| Notes taken from the list | The handler, unless interrupted | Under the hold |
| `member_asks`, `jl_member_check_tasks` | The handler, unless interrupted | Under the hold |
| The hook's task-local state | The hook's own `finally` | Not interrupted: the hook's call is inside the hold |
| The library's `_CHECKED` entry `InProgress` | Nobody, in a window before its `try` | Not interrupted, for checks the runtime asks. At a declaration: finding 493 |
| Leases of inference, `engine_nqueued` | Nobody; a collection ends some (`jl_engine_sweep`) | Held in `jl_call_in_typeinf_world`. A throw ends those the call took (`jl_engine_end_leases`) |
| The JIT's tables, `threads_in_compiler_phase` | Nobody | The entries of `jitlayers.cpp` hold |
| Code emitted and not compiled | Held by address, not rooted | Rooted until it is compiled (`jl_root_emitted`, `src/staticdata.c`). It replaces the permanent root that finding 364's fix gave ended blocks |
| A package image's restore; its registration and `__init__`s | Nobody: a second restore of the same image crashes | Held in `_include_from_serialized` (`base/loading.jl`) and in the session store's `load_list` |
| The locks | `jl_eh_restore_state` | The same |
| The timing bit of `reentrant_timing` (bit 0) | Nobody | **Not fixed**: `@time` then counts no compile time in that task. Plain Julia (§6) |
| The lock of the `IOStream` that reads a cache file (taken out at the merge, below) | Nobody | The stream has none: `lock = false` in `loading.jl` and `sessionstore.jl`. Other streams: **not fixed**, plain Julia (§6) |

A task that *waits* for another task's check has changed nothing. It is interrupted at once.

### What the rule needs, and what stands beside it

Two of the five commits fix defects of plain Julia that are older than 391 and 437 and are not needed for them. They were built because the stage's checks (a precompilation and a load that are interrupted end cleanly) met them. Each is a commit of its own and can be left out:

- `ca82f043ce`, the exit by a signal waits for the hold (`src/signals-unix.c`, finding 491);
- `1a302dc088`, cache files are read from streams without a lock (`base/loading.jl`, `base/sessionstore.jl`, finding 491).

**Taken out at the merge (2026-12-23): `1a302dc088`.** It fixed a defect of plain Julia that the design does not make worse (103 of 288 processes on v1.13.2), and the triage rule records such a defect. So on the merged Julia, a Ctrl-C while a cache file's checksum is read can again hang the process at its exit. The rows below that name the commit are of the stage's build. `ca82f043ce` stays: with members the hang at exit came at 10 of 50 moments on `next`, against 1 of 50 for a plain package on v1.13.2 (the table in §3).

The hold in `loading.jl` (`f0a52ea59f`, finding 492) is the rule applied to a package image's restore. The JIT's roots (finding 490) are needed: without them wrong values stay (§1 (b)).

## 3. Before and after

**One interrupt at each point where Julia can throw one** (E-845; `points.sh`, `prog/points.jl`, `prog/intpoint.c`). Each run throws at one named point, then checks the state, the same call on another thread, the same call here, and a fresh use. Each point is counted once.

| Scenario | v1.13.2 | `next` | `fix` |
|---|---|---|---|
| `block` | – | 643: 469 swallowed, 6 wrong, 5 hang, 5 state left | 201: **0** |
| `func` | – | 705: 3 swallowed, 3 wrong, 110 hang, 111 state left, 1 died | 149: **0** |
| `pass` | – | 444: 367 swallowed, 5 wrong, 5 hang, 2 state left | 72: **0** |
| `refl` | – | 1051: 442 swallowed, 4 wrong, 415 hang, 416 state left | 205: **0** |
| `gen` | – | 592: 475 swallowed, 5 wrong, 4 hang, 3 state left | 144: **0** |
| `decl` | – | 852: 3 swallowed, 3 wrong, 123 hang, 126 state left | 695: 3 swallowed, 3 wrong |
| `plain` | 65: 2 state left | 92: 2 state left | 91: **0** |
| `prefl` | 556: 541 hang, 541 state left, 4 died | 17: 15 hang, 15 state left | 137: **0** |
| `pblock` | 95: 2 state left | 122: 2 state left | 121: **0** |

Each cell: the points thrown at, then what they left. Logs: `points-next`, `points-vanilla`, `points-pblock` (its `next` is `89d9f2c4a3`), `points-fix`. `prefl` on `next` was stopped early: nearly every point hangs.

- "Swallowed": the call returned as if there were no interrupt.
- The scenarios: `block`, `func`, `pass`: a failing member in a top-level block and in a function, and a passing member; `refl`: `Base.return_types` over a member; `gen`: a member used in a generator's result; `decl`: declarations; `plain`, `prefl`, `pblock`: a function, reflection and a block with no trait.

**Interrupts at random times** (E-846; `probe.sh`, `probesum.py`), 24 processes a row unless given:

| Program | Threads | `next`: interrupts; processes wrong, that hang, of | `fix`: the same | Logs |
|---|---|---|---|---|
| `intr3 20 6` | 3 | 380; 0, 3 of 24 | 476; 0, 0 of 24 | `intr3-fix`, `intr3-next` |
| `intr3 300 6` | 3 | 6,125; 0, 24 of 24 | 7,140; 0, 0 of 24 | `intr3-fix`, `intr3-next` |
| `intr3 20 6` | 2 | 380; 0, 4 of 24 | 479; 0, 0 of 24 | `intr3-two-threads` |
| `intr3 300 6` | 2 | 6,136; 0, 24 of 24 | 7,136; 0, 0 of 24 | `intr3-two-threads` |
| `intr2 15 7` | 3 | 31,479; 6, 24 of 24 | 29,921; 0, 0 of 24 | `intr2-fix`, `intr2-next` |
| `intr2 15 40` | 3 | 6,443; 24, 24 of 24 | 7,659; 0, 0 of 24 | `intr2-fix`, `intr2-next` |
| `intr2 15 40` | 1 | 6,597; 24, 24 of 24 | 7,607; 0, 0 of 24 | `intr2-one-thread` |
| `intr4 300 6` | 4,0 | 7,194; 2, 24 of 24 | 28,800; 0, 0 of 96 | `intr4-fix`, `intr4-next` |
| `intr4 300 -2` | 4,0 | 0; 0, 0 of 48 | 0; 0, 0 of 48 | `intr4-control` |
| `intr 15 40` | 2 | 2,019; 7, 0 of 24 (exit 1 ×17) | 2,283; 0, 0 of 24 (exit 1 ×17) | `intr` |

- `intr` stops where an interrupt reaches the program between its `try` blocks (exit 1), on both builds; this is the program's.
- `intr3` on the fix ran with the last part's globals made beforehand (`IP_CTL=global`). Without that, 2 of 24 processes (2 threads, 20 interrupts, `logs/intr3-f0a52ea59f.log`) gave one wrong value. **No interrupt causes it** (finding 494): `logs/intr3-world.log` sends none, and a new global defined 1 ms into another task's block gives the wrong value in 22 of 24 processes; with the global made beforehand, in 0 of 192.

**Other checks** (E-847):

| Check | v1.13.2 | `next` | `fix` | Log |
|---|---|---|---|---|
| 200 interrupted blocks, then 2,000 others, 3 processes: wrong values | 1 of 3,000 | 2 of 400, in each of 3 (on `89d9f2c4a3`) | 0 of 6,000 | `stale-vanilla`, `stale-before`, `stale-fix` |
| A load interrupted 0 to 0.5 s in, then loaded again (Pkg; also RP and PI, which use members) | 10 loads: 4 crash | 37: 11 crash, 3 hang, 1 with wrong values | 37: all right | `load` |
| `using Pkg` interrupted while its cache files are read, 48 processes: do not end | 1; an earlier run, 103 of 288 | 9 | 0 of 192; on `1a302dc088`, 1 of 288 (§6) | `exit`, `exit-odd` |
| A plain package's precompilation interrupted at 50 moments: does not end | 1 | 2 | 0 | `worker-plain` |
| The same, a package that uses members | – | 10 | 0 | `worker-members` |
| Throws that are no interrupt, 21 lines | – | – | the same 21 lines as `next` | `throws` |
| Base's tests `loading`, `precompile` | – | pass | pass | `base` |
| Base's tests `misc`, `threads_exec` | – | 1 failure each | the same counts of failures | `base`, `base-*-*.txt` |
| Gates n203 to n206 | n205, n206 fail | all four fail, 2 runs | pass, 10 runs | `gates` |

In 2 of the 192 processes on the fix (1 of 288 on v1.13.2) the program ran to its end and its output, one line to a file, was missing. The cause is not known.

## 4. How soon Ctrl-C acts (E-848, `logs/soon.log`)

Seconds from the first signal to the interrupt in the program, for a call of about 3 s that is interrupted 0.3 s in. "Once": one Ctrl-C. "More": Ctrl-C again every 0.1 s.

| The call | `next`, once | `fix`, once | `fix`, more |
|---|---|---|---|
| one long inference | 1.66 | 1.69 | 0.43 |
| one long inference by reflection | 0.00 | 1.26 | 0.43 |
| one long check of a member | 0.00 | 1.29 | 0.43 |
| a check whose hook computes for 3 s | 0.02 (its value: swallowed) | 2.70 | 0.40 |
| a check whose hook sleeps for 3 s | 0.02 (its value: swallowed) | 2.71 | 0.40 |
| waiting for another task's check | 2.71 (its value: swallowed) | 0.00 | 0.00 |
| `using` a package whose `__init__` takes 3 s | 0.00 | 2.70 | 0.40 |

- One Ctrl-C acts at the end of the held step. For user code this is a step of the compiler, one member's check, or one package's restore and `__init__`s: 0.01 to 0.2 s in `logs/load.log`, as long as the step at worst.
- Several quick ones act after 0.4 s, whatever is held.
- What waits longer than on `next`: reflection, a long check, and a package's `__init__`. On `next` the first two were interrupted at once, and that was the defect. A package's `__init__` was interrupted at once, and `using` again then left the package uninitialized.

## 5. The cost (E-849)

Instructions of the whole program below, of `using Pkg` alone, and of a start (`logs/instr.log`):

| 10^9 instructions, median of 5 | `next` | `fix` |
|---|---|---|
| the program below | 46.32 | 46.27 |
| `using Pkg` | 2.19 | 2.19 |
| a start | 0.43 | 0.43 |

Milliseconds, the median of 20 processes, the builds in alternating order, [least, most], twice (`logs/cost-turn1.log`, `cost-turn2.log`). The machine is shared, and its clock moves these by more than any difference here:

| | `next` | `fix` | |
|---|---|---|---|
| first call, 15 functions | 2035.9 [1978.1, 2113.0] | 2037.5 [1983.3, 2146.7] | +0.1 % |
| first run, 400 small functions | 1154.0 [1114.0, 1221.0] | 1159.2 [1121.5, 1212.0] | +0.5 % |
| 400 blocks | 1186.2 [1149.8, 1269.6] | 1189.7 [1153.5, 1239.2] | +0.3 % |
| inference alone, 6 functions | 187.2 [179.7, 196.1] | 187.6 [175.7, 202.3] | +0.2 % |
| first uses of 200 passing members | 1957.7 [1820.7, 2079.3] | 1949.2 [1832.3, 2090.7] | -0.4 % |
| first uses of 100 failing members | 1214.3 [1127.6, 1360.5] | 1201.3 [1092.2, 1360.8] | -1.1 % |
| using Pkg | 381.9 [353.6, 714.9] | 360.1 [343.7, 653.8] | -5.7 % |
| 10^6 dynamic calls | 48.4 [22.9, 50.2] | 48.2 [46.6, 53.7] | -0.3 % |
| first call, 15 functions | 1954.0 [1949.5, 1960.6] | 1957.9 [1921.0, 1967.0] | +0.2 % |
| first run, 400 small functions | 1106.3 [1102.3, 1110.5] | 1111.3 [1097.2, 1116.8] | +0.5 % |
| 400 blocks | 1134.5 [1127.0, 1139.6] | 1136.9 [1119.9, 1141.9] | +0.2 % |
| inference alone, 6 functions | 177.4 [168.5, 187.2] | 178.8 [173.6, 181.8] | +0.8 % |
| first uses of 200 passing members | 1752.8 [1738.9, 1763.3] | 1751.8 [1731.2, 1765.2] | -0.1 % |
| first uses of 100 failing members | 1027.7 [1020.2, 1041.6] | 1034.9 [1008.9, 1049.0] | +0.7 % |
| using Pkg | 368.2 [346.0, 856.2] | 353.6 [326.2, 791.4] | -4.0 % |
| 10^6 dynamic calls | 46.8 [23.2, 51.7] | 48.2 [24.8, 52.3] | +3.0 % |

## 6. What plain Julia leaves half done by itself

Programs with no trait, on v1.13.2:

| What | Shown by | Fixed here |
|---|---|---|
| The inference depth and the leases, after an interrupt in inference or reflection. Another thread then waits for ever | `logs/points-vanilla.log`; gate n205 fails on v1.13.2 | Yes |
| An interrupted block's code, run by a later block | `logs/stale-vanilla.log`: 1 of 3,000 later blocks returned an earlier block's value; gate n206 (1) | Yes |
| Ctrl-C during `using`: the next `using` crashes in `jl_read_reloclist` | `logs/load.log`; gate n206 (2) | Yes |
| Ctrl-C while a package precompiles: the worker's exit hooks run on top of the compile they interrupted and wait for it, so neither process ends. A second Ctrl-C ends it (Julia's source calls this unavoidable) | `logs/worker-plain.log`; on `next` also `logs/exithook.log`; the stack in `logs/exit-stack.txt`; gate n206 (3) | Yes, on Unix except macOS. A step that holds longer than 3 s can still end so |
| Ctrl-C while a cache file's checksum is read: the `IOStream`'s lock stays held (`base/iostream.jl` unlocks with no `finally`). The process hangs at its *exit*, in the stream's finalizer | `logs/exit.log` | Yes, for the files a load reads. **No** for a program's own streams, and other locks of Base released with no `finally`: 1 of 288 processes still did not end, against 103 on v1.13.2 (`logs/exit-odd.log`, on `1a302dc088`; it held one lock at the end) |
| Ctrl-C in the initializer of a `OncePerThread` (most likely one of the scheduler's two in `base/task.jl`; not traced): "initializer failed previously" for good, and the process ended | 1 of 96 processes with 28,800 interrupts, `intr4` on `ca82f043ce` (`logs/intr4-ca82f043ce.log`) | **No** |
| The timing bit of `reentrant_timing`: `@time` counts no compile time in that task | read in the source | **No** |
| An error, or a forced interrupt, in `__init__`: `using` again leaves the package uninitialized | `logs/soon.log`, `init` | Only for one Ctrl-C |

**Changes to Julia's own code that plain programs meet** (flagged by the project's rule for Base): `jl_call_in_typeinf_world` (reflection), the JIT's entries and roots, `loading.jl` (the hold; streams without a lock), `jl_exit_thread0`. The guarantee they touch: a plain program computes the same values, and an interrupt reaches it, later by at most the held step.

### The oracles

On `c4733c5e97`, all of them ([`../oracle-runs/m391-final/`](../oracle-runs/m391-final/summary.md)): nothing unexpected. Every list of failing items is the same as in `merge-m368-m1`, `next`'s own run. Gates: 210 passed, 1 known (n75).

## 7. What is not checked

- macOS and Windows: `jl_exit_thread0` is changed in `signals-unix.c` alone. The holds are shared code, not run there.
- MMTk: the new root is in `gc-mmtk.c`, not built.
- A forced interrupt at each point. Its handlers were read, and run by `soon.sh` "more" only. It can jump over C++ frames of the JIT, as in plain Julia.
- An interrupt while a session store is loaded: the hold is there, no probe throws in it.
- The merge with m424 and m368 put two more states in `gf.c`: the query world and the could-join mode, changed around a subtype question (`guard_of_match`, `method_morespecific_in_world`). The first runs under the cache's lock, which holds. The second can be left by an interrupt; the mode it leaves is the task's normal one. Read, not probed on its own.
- The points are those of one warmed-up run of each scenario, distinct by the six innermost frames.

### How to run

- `final.sh` starts every table above, a job each. Single tables: the head of each script gives its arguments.
- The gates: `GATES="n203 n204 n205 n206" gates.sh <log>`.
- Logs kept from earlier heads: `exit-odd.log` (`1a302dc088`), `stale-before.log` (`fix1` is `8c7406f0b1`, without the JIT's roots), `defrace.log`, `intr3-world.log`, `intr4-world-*.log`, `points-pblock.log` (`next` and plain Julia).

## 8. Findings

- **391, 437: fixed.** Gates n203, n204.
- **490 (plain Julia, fixed).** An interrupted top-level block's code can be run by a later block. §1 (b), gate n206 (1).
- **491 (plain Julia, fixed but for two).** What v1.13.2 leaves half done after an interrupt: the depth, the leases (gate n205), `engine_nqueued`, the exit on top of a compile (gate n206 (3)), the lock of a cache file's stream. Open, all one pattern (Base's Julia code that changes a state with no hold and no `finally`): the lock of a program's own `IOStream`, which hangs the process at its exit; `OncePerThread`'s failed state; the timing bit. Proposal: hold the interrupt in `@_lock_ios` and `@lock_nofail`, once its cost for a write of one byte is measured, and let an interrupted initializer run again.
- **492 (plain Julia, fixed for one Ctrl-C).** Ctrl-C during `using` makes the next `using` crash. Gate n206 (2). Open: a throw in `__init__` leaves the package uninitialized for good; with TraitWorld its hooks are then missing, and a failing member answers (`logs/load.log`, `next RP 0.13`). On the fix this needs several quick Ctrl-C's.
- **493 (TraitWorld, open).** The library's `catch` blocks swallow an interrupt at a *declaration*, which the runtime does not hold: 3 of 695 points, all in `_check_contract!` (`logs/points-fix.log`, `decl`). The declaration then stands unchecked. The fix is the library's: `catch` rethrows an `InterruptException`, and `_CHECKED`'s `InProgress` entry is made inside its `try`.
- **494 (open, a wrong value with no interrupt).** While one task evaluates a top-level block with a failing member, another task defines a method or a new global. The block then returns the value the member should refuse. `logs/defrace.log`: about 3 in 10 blocks under constant definitions, on `next` and `fix`; 0 when the other task only compiles. `logs/intr3-world.log`: one definition at the right moment, 22 of 24. Its cause is not known. By the triage rule it needs a stage of its own.

## 9. Rule choices (mine)

- **A check holds one Ctrl-C until it ends.** The alternative, an interruptible hook, needs every `catch` in every library's hook to be right.
- **An interrupt is no answer about a member.** It is not kept as "failed"; the next use asks again.
- **Reflection holds per call.** A long loop over reflection is interrupted between its calls.
- **A forced interrupt in inference stops the call,** instead of an "Internal error" message and a call that runs on uninferred.
- **`using` holds one Ctrl-C through a package's restore, registration and `__init__`s.** It touches plain packages: a long `__init__` needs several Ctrl-C's.
- **An exit by a signal waits up to 3 s for a held step.** A second signal ends the process at once.
- **The JIT roots what it has emitted** until it is compiled, in place of the permanent root for ended blocks.
