# w352-review: the review of stage w352 (findings 364 to 369; E-711 to E-719)

The probes and logs of the review of julia `w352` 21ea90d40f (findings 352, 357): design repository, `writeup/reviews/2026-12-22-w352.md`, which holds the verdict and the findings. Written while the design documents are paused.

- **Builds:** `next` 4d0484c6b0 (`julia-next`); the fix 21ea90d40f (`wt/w352-julia`); the probe build (`wt/w352r-julia`, label `r`): the fix with `prog/probe-build.patch`, whose switches are read from the environment:
  - `W352R_ROOT=1`: the ended block's CodeInstance rooted (364);
  - `W352R_BITS=1`: the instance's bit set only from a lookup at its own signature (365);
  - `W352R_GEN=1`: a block ended where a noted use failed since its inference began, in place of "its queue failed a use or it waited" (366, 367);
  - `W352R_HOLD=1`: a drain counted as active from before it takes the list (366).
- **Library:** TraitWorld fcf25c3 (the workspace's checkout). **Depot:** `wt/w352r-depot`.
- **The members:** `prog/pkgs/RP/src/defs.jl`. `FW` fails its check at `Grow` (its own result is `1.5` where `Int` is declared); `GW` and `GV` pass (`2`).

## How to run

From the workspace root, each through `tools-local/onnode.sh -c <cores> -m <mem> -t <time> --`, with `X=experiments/implementation/w352-review`:

| ID | What | Run | Log |
|---|---|---|---|
| E-711 | top-level blocks at every shape the copy must keep | `bash $X/ab.sh blocks1 1 <way> …` | `blocks1-{next,fix}.log` |
| E-712 | the rule on other paths | `bash $X/ab.sh paths 4 <way> …` | `paths-{next,fix}.log` |
| E-713 | 364: values and crashes of blocks around collections | `bash $X/gcrep.sh 8 200 fail pass plain`; `bash $X/nat.sh`; `bash $X/newgates.sh` | `gcrep*.log`, `natural.log`, `natural-n.log` |
| E-714 | 367, 369: blocks while other tasks run checks | `bash $X/thr.sh`; `bash $X/hang.sh`; `bash $X/crash.sh <label> <tree>`; `bash $X/race.sh` | `thr*.log`, `hang-next.log`, `crash-*.log`, `race.log` |
| E-715 | 366: a use of a member another task asks again | `bash $X/known.sh` (`SUFFIX=-hold ONLY=rooted+gen+hold K=8`) | `known*.log` |
| E-716 | 357's entry: warm calls against cold ones, random | `bash $X/fuzz.sh 100 8` | `fuzz.log` |
| E-717 | 368 reduced, with and without a set, and on stock 1.13.2 | `prog/widevararg.jl [plain]` | `widevararg.log` |
| E-718 | 365: the instance's bit and an image's code | `prog/bits.jl <warm\|cold>` | `bits.log` |
| E-719 | costs: `vs`, after a failure, plain code, C-201 | `bash $X/vs.sh 6`; `bash $X/sticky.sh 3`; `bash $X/stickyfail.sh`; `bash $X/c201.sh` | `vs.log`, `sticky*.log`, `c201.log` |

- **Gates:** `bash $X/gates.sh [build|fixes]` runs the stage's gates and the member hook's (`gates-*.log`). `gates/n145` to `n147` are proposed, not in force; `newgates.log`:

| Proposed gate | Finding | `next` | The fix | All four switches on |
|---|---|---|---|---|
| `n145_ended_block_kept` | 364 | FAIL (352's `1.5`) | FAIL | PASS |
| `n146_instance_bit_own_signature` | 365 | PASS | FAIL | PASS |
| `n147_wide_entry_union_guard` | 368 | FAIL | FAIL | FAIL (not addressed) |

## Notes on the logs

- The headers say `built 4d0484c6b0*` for the fix: its binaries were built from the edited tree before the commit. The tree is clean at 21ea90d40f and its sources are older than its libraries, so they are the commit's.
- `gcrep-r-noroot.log` has no line for process 5: it printed nothing the filter keeps.
- `known.log`'s lines for `next` show only the first internal error printed; its counts are in `known-next.log`, from one process.
- `known-1.log` is the first version of the program (the block invokes `run1`, so it keeps an edge); its `rooted` lines failed on a wrong depot and count for nothing.
- `race.log`: the probe build under `threads.jl shared`; most processes end by 369, those that end have no wrong value.
- `gates-fixb141.log`: n141 alone, run with a longer limit after the first run was stopped at 400 s.
