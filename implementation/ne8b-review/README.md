# ne8b-review: probes for the recheck of stage ne8b (E-766 to E-769)

The review: `writeup/reviews/2026-12-23-ne8b.md` in the design repository. Reviewed: TraitWorld `ne8b` 1b654e2, experiments
`ne8b` c8e3b315. Julia: `wt/w352-julia` 21ea90d40f. The engine is on (`prefs-on/`) unless `SETTING=off`.

Every script runs from the workspace's root through `tools-local/onnode.sh`; the scripts' heads give the arguments.

| | Script | Logs |
|---|---|---|
| E-766 | `table.sh <label> [cases]`: the review's 161 cases (`mkpkgs.py`, `cases.jl`) in the harness of `../ne8b/probe.jl`; `OURS=1`: the stage's 232 cases in the same harness | `table-v3` (all), `table-v1`, `table-v2` (the first two rounds), `table-ours` |
| E-767 | `run.sh <label> session.jl`, `crash.jl` (`SETTING=off`): what Julia does itself. `reach420.sh`: finding 420's reach. `trusted.sh`: a declared function of a package whose pass has ended | `session-off`, `crash-off`, `reach420`, `trusted-*` |
| E-768 | `asklint.jl <bounds.jl> allow.txt`: the engine's questions outside the noting functions. The line `ASKS DIFFER` of `table.sh`: a held entry whose fresh pass asks other questions | `asklint`, `table-v3`, `table-ours` |
| E-769 | `mkmut.sh`, `mutants.sh <kind>…`: the stage's table on an engine with one kind of question dropped. `trial.diff`: a trial fix of 423, 425 and 426. `stage.sh rows.sh\|cores.sh swallow`: the corpus and the cores with every `catch` of the engine reporting (`swallow.diff`) | `table-mut-*`, `table-vmut-*`, `table-trial`, `table-trial-ours`, `rows-swallow`, `cores-swallow` |

A case is judged as in `../ne8-review/README.md`. "No answer" in the review's table: the package is refused at its own check, so
the case asks nothing (56 of 161).

## Results (2026-12-22)

- The review's cases: 16 wrong acceptances and 4 passes held wrongly, of 105 with an answer (`table-v3`). The stage's 232: PASS (`table-ours`).
- With the trial fix: 9 wrong acceptances, all of finding 424 (Julia's side); the stage's table still passes (`table-trial`, `table-trial-ours`).
- The stage's table on a broken engine: it fails for 9 kinds of 14; `subtype`, `meet`, `passed`, `residuals` and `trusted` can be dropped unseen.
