# The judge's probes (E-991)

Small runs that settle a question of `../REVIEW.md`. Each is a job of minutes, run on 2026-12-25 through `tools-local/onnode.sh` (QoS standby). They read julia `next` (`wt/ends-julia`, f62ad2edb9), plain v1.13.2 (`julia-vanilla`) and the dossier's project and depot; they write only to `wt/judge-tmp` and `wt/judge-depot`. `env.sh` holds the paths.

| Question | Script | Log | What it shows |
|---|---|---|---|
| What does one compile cost at least? | `jit.jl` (in `small.sh`) | `logs/jit.log` | 2.06 ms for a trivial function, plain and `next`; compiling 300 from one caller does not help |
| Where does that go? | `jitprof.jl` (in `small2.sh`) | `logs/jitprof.log` | LLVM 64 % of the cycles; the pass manager's set-up per module about 12 % |
| What does the prompt compile per result? | `repl-inputs.jl` (in `small.sh`) | `logs/repl-inputs.log` | about 45 ms for each new type of result: the hand-over closure |
| Does one type for the hand-over repair it? | `repl-boxed-patch.jl`, `small3.sh` | `logs/repl-control.log`, `logs/repl-boxed.log` | 44 ms less for each new type, plain v1.13.2 |
| The same on the target session | `session-boxed.sh` | `logs/session-boxed.log` | 3.37 → 2.77 s after the start, 180 → 143 instances, on `next` |
| What does the first check compile? | `check-trace.jl` (in `small2.sh`) | `logs/check-trace.log` | 121 instances, 1.18 s; five are one closure of the compiler per captured type |
| Which sites note what a later round infers again? | `rounds-kinds.jl`, `rounds-kinds.sh` | `logs/rounds-kinds.log` | 165 of 215 instances are noted at calls outside a contract, 50 only at declared operations |
| Does a narrower note save time? | `rounds-narrow.jl`, `rounds-narrow.sh` | `logs/rounds-narrow.log` | a quarter fewer instances ended, the same verdict and members, no time saved |

To run one: `source env.sh` of the workspace, then `tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- bash <script>.sh`.

Notes:
- `small.sh` was the first batch; it also ran the profile and the trace that `small2.sh` runs again alone.
- `repl-boxed-patch.jl` must be evaluated before the prompt starts (`-i -e 'include(…)'`): the backend's loop runs in the world it was started in. The control is started the same way.
- `rounds-kinds.jl` and `rounds-narrow.jl` replace functions in the running compiler, as `wt/mem-exp/implementation/mem/trial.jl` does. The first check of each process also compiles the changed compiler; read the second and third.
- The session's wall times are from a node at load 57 to 62 of 128.
