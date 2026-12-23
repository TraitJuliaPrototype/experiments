# E-886: why a child of gate n92b said nothing (finding 530)

In the merge oracles of m440 gate n92b failed once: a child process ended with exit 0 and an empty output (case "constant", 2 threads).

| Program | Build | Runs | Silent, exit 0 | Log |
|---|---|---|---|---|
| the gate's child (`child.jl`) | `next` 0086605708 | 300 | 6 | `logs/child.log` |
| the same | m440 with its review's fixes, cbae4ae030 | 300 | 3, and 1 error of the gate itself | `logs/child.log` |
| the same shape with no traits (`plain.jl`) | v1.13.2; `next` | 600 each | 0; 0 | `logs/plain.log` |
| the child with markers written past Julia's streams (`A.jl`) | `next` | 400 | 7 | `logs/variants.log` |
| `plain.jl` after `using Traits` (`B.jl`) | `next` | 400 | 1 | `logs/variants.log` |
| the child with the gate's two faults fixed (`C.jl`) | cbae4ae030 | 1000 | 0 | `logs/fixed.log` |

- **What is lost:** the flush at exit. The markers show that the line was printed into the stream's buffer (110 bytes) and that the exit hooks ran.
- **Not m440's:** `next` has it at least as often. Stage m391 saw one line missing in 1 of 288 processes on v1.13.2 (`../m391/README.md`).
- **The cause, by reading only:** `jl_gc_run_all_finalizers` (`src/gc-common.c`, the same as v1.13.2's) queues every finalizer, that of `stdout`
  among them, and gives the lock back before `run_finalizers` takes the queue. Another thread can take it in between, and the process ends first. Not shown by a run.
  Why the child loses it more often than `plain.jl` is not known.
- **The gate's faults, fixed:** it relied on that flush (it now flushes), and one thread searched `LOG` while another grew it
  (`logs/child-race.txt`; it now reads an atomic flag).
