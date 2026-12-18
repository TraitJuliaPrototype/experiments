# FT-A3 (a): the mode value and the record of each inferred call, in shadow (W-192, move 3 steps (e) and (a))

Steps (e) and (a) of [move 3's design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) (§5, §4 step (a), §2,
§3, §7, §9), after [its Opus review](../../../writeup/reviews/2026-12-18-fta3-design.md) and the main session's decisions
on it. By one Opus agent, no further agent. **Nothing switches:** every present reader keeps deciding; the record is only
written and compared. The registry's E-598.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `fta3a` | `next` fbf12a7546 | `wt/fta3a-julia` (seeded from `julia-next` by `wt/fta3a-seed.sh`) |
| TraitWorld | `fta3a` | `unified` 05cd994 | `wt/fta3a-tw` |
| TraitDifferentialEquations | — (no change) | `unified` 21797a5 | `wt/fta3a-tde` (its `Project.toml` names `../fta3a-tw`, not committed) |
| experiments | `fta3a` | `main` 55aaceb2 | `wt/fta3a-exp` (this directory; gate `n108_call_record`) |
| writeup | `fta3a-writeup` | `main` 28240f6 | `wt/fta3a-writeup` |

(The sections below are filled as the runs come in.)
