# ne8-review: probes for the review of stage ne8 (E-760 to E-765)

The review: `writeup/reviews/2026-12-22-ne8.md` in the design repository. Reviewed: TraitWorld `ne8` 13ec341, experiments
`ne8` e9dcf90e. Julia: `wt/w352-julia` 21ea90d40f unless a log's header says otherwise. The engine is on (`prefs-on/`)
unless `SETTING=off`.

Every script runs from the workspace's root through `tools-local/onnode.sh`. The scripts' heads give cores and arguments.

| | Script | Logs |
|---|---|---|
| E-760 | `probe.sh <label> [cases]`: the probe table, one case per process. `mkpkgs.py` writes the packages, `probe.jl` holds the cases. `FROM=source`: the checking session. `arms.sh <label>`: on both julias, and with ne7's library | `probe-final-{image,session,trial}.log`; `probe-r4-*.log` (the arms) |
| E-761 | `stage.sh <script of ne8> <label>`: the stage's own scripts on another julia or library | `rows-stage-*`, `cores-stage-*`, `probe-{image,source}-*`, `settings-w352`, `keepsize-*` |
| E-762 | `ver.sh`: a dependency in another version | `ver-r1.log` |
| E-763 | `net.sh`: gates n93, n95, n96 with the engine; `net2.sh`: a small pair (finding 372); `n36.sh`: gate n36 | `net-r2*`, `net2-r1.log`, `n36-*` |
| E-764 | `users.sh`: the library's image and load, ne7 and ne8 alternating, without and with the engine | `users-r1.log` |
| E-765 | `misc.sh`: an interrupted re-check (`interrupt.jl`); an entry at a trait whose member breaks it (`box.jl`); `baked-run.log`: two packages the stage lets precompile, run | `misc-r1.log`, `baked-run.log` |

The full oracles on w352-julia, engine off: `../oracle-runs/ne8r-full`.

## How a case is judged

The packages are loaded from their images and the world is changed. A module in `@enforce_fully_typed` that calls the
package's entry is checked. Then, in the same process and so in the same final state, every table of the engine is emptied,
the packages are checked again from their methods, and a second such module is checked.

- **WRONG ACCEPTANCE**: accepted with the kept verdict, refused after the fresh check.
- **PASS HELD WRONGLY**: the package's pass is held and a fresh check refuses it; the dependent is refused by another rule.
- **stricter**: refused with the kept verdict, accepted after the fresh check.

The entries make the interesting call on a branch (`x > 9 ? … : 1`). Without it the dependent is refused by its own raise
rule, "every run raises a MethodError", and a wrongly held pass does not show.

## Results (125 cases)

| | wrong acceptance | pass held wrongly | stricter | same | no answer |
|---|---|---|---|---|---|
| the stage, from the image | 29 | 1 | 3 | 91 | 1 |
| the trial fix (`trial.diff`), from the image | 0 | 0 | 3 | 119 | 3 |
| the stage, in the checking session | 72 | 1 | 3 | 41 | 8 |

- "No answer": the case's package is refused at its own check. `hasmethodT` in every arm; `bakedisa` and `bakedapplicable`
  under the trial, which is the right answer.
- `probe-r4-*` are the arms with fewer cases: the same 19 wrong acceptances from the image on w352-julia and on ne5r-julia
  (d6bdd51ceb), and the same 65 in the session with ne7's library and with the stage's.
- The r4 arms' fresh check still read deleted methods; the final logs' does not.

`trial.diff` is a trial against 13ec341, to show that the proposed rule closes the cases. It is not a finished fix.
