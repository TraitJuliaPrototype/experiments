# FT-A3 (b): S3, S4 and `fully_typed`'s root causes from the record (W-192, move 3 step (b))

Step (b) of [move 3's design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) (§3, §4, §9), with its two
preconditions from [the Opus review of (e) and (a)](../../../writeup/reviews/2026-12-19-fta3a.md): S3 ("settled below"
per strongly connected component of records) and S4 (a constant's frame without a record read by its code's bits; compiler
C-188). By one Opus agent, no further agent. The registry's E-599, E-600, E-601.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `fta3b` | `next` 61c6ba31b3 | `wt/fta3b-julia` (seeded from `julia-next` by `wt/fta3b-seed.sh`; `seedcheck.sh --fix`: 17 manifests fixed) |
| TraitWorld | `fta3b` | `unified` a1892da | `wt/fta3b-tw` |
| TraitDifferentialEquations | — (no change) | `unified` 21797a5 | `wt/fta3b-tde` (detached; its `Project.toml` names `../fta3b-tw`, not committed) |
| experiments | `fta3b` | `main` 09cd3dca | `wt/fta3b-exp` (this directory; gates `n108`, `n109`, `n110`) |
| writeup | `fta3b-writeup` | `main` 12598a1 | `wt/fta3b-writeup` |

## How to run

On a compute node, from the workspace root (`tools-local/onnode.sh`, QoS standby), as step (a)'s scripts (`../fta3a/`),
with the stage's trees:

```
tools-local/onnode.sh -c 8 -t 3:00:00 -- bash <this>/check.sh <label> corpus lib all 'wt:n10[89]_*' 'wt:n110_*'
DEPOT=wt/fta3b-depot-shadow tools-local/onnode.sh -c 4 -m 32G -t 3:00:00 -- bash <this>/shadow.sh <label> cprows session rows tablecore
DEPOT=wt/fta3b-depot-shadow-ode tools-local/onnode.sh -c 4 -m 48G -t 3:00:00 -- bash <this>/shadow.sh <label> odecore
SHADOW=1 tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/check.sh <label> 'n9_*' 'n74_*' 'n8[345]_*' 'n95_*' 'n101_*'
julia --startup-file=no <this>/s3order.jl                                        # E-599
julia --startup-file=no --project=<the library> <this>/reports.jl                # E-601
tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/m-builds.sh <label>
tools-local/onnode.sh -c 16 -t 4:00:00 -- bash <this>/suites.sh <label> [tde forks nd mbuilds]
bash <this>/summarize.sh logs/shadow-*-<label>.log
```

`wt:<pattern>` runs the stage's own gates (this worktree's `gates/`), which the workspace's `run_all.sh` does not see.
Each writes `logs/<what>-<label>.log`; a preempted job is run again with the same label.

## 1. S3: "settled below" per strongly connected component (julia `Compiler/src/callrecord.jl`)

- **The rule.** A record's answer is the greatest over its reach of each record's own part: a row not settled, or a
  target whose code's bits say a fault lies there, makes it *not settled*; a target with no code yet (a recursion
  cycle's member inference has not finished, a match inference did not reach) makes it *not known*, which is not settled;
  else *settled* (`SB_SETTLED < SB_UNKNOWN < SB_NOT`). So it is decided per strongly connected component of the records'
  targets (Tarjan's walk, iterative: `settled_below(sb, rec)`, `SBWalk`): every member of a cycle of calls gets one
  answer, whatever record the first question was about. A record whose own part is not settled ends its walk there (an
  answer that absorbs everything above it).
- **The memo is out of the record** (`CallRecord` has no `settled` field; its fields are all `const`): the answers of
  one process of questions are a `SettledBelow`, made per record written (`write_call_record!`), and a check's own
  (`ClosedCheck.below`) keeps, for the round, only the answers no target without code took part in, which no later code
  changes within the round; it is emptied at each round and at the check's end. So an image keeps only what the record
  states.
- **Where it decides:** the marking of a call into which constants propagated (read at its constant's frame, at both, or
  at its instance; compiler §2.7). Readers 1 and 4 in shadow read the rows' kinds and targets, not the answer.

## 2. S4: a constant's frame without a record, read by its code's bits (closes compiler C-188)

- In a session only frames of a method in a fully typed mode carry a record, so Base's constant frames (`ntuple(f, 3)`,
  `setproperty!` at a constant name) have none. Such a frame is now read by its code's bits (`frame_settled` already
  computed them): the row's target is `FrameBits(instance, effects)`, `below` the frame's bits, and the call is marked to
  be inlined where the frame is settled and the instance is not; read at both (the instance and the frame's bits) where
  neither is (`row_targets!`).
- Gate `n108_call_record` (4) flipped: `cp2_108`'s row is marked, its target the frame's bits, nothing left to dispatch
  below it.
