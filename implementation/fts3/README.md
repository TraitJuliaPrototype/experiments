# FT-S3: the profile of the package check by owner, `TraitBase`, the option `surface`, the check that stops at a declaration (W-192 item (2b))

Stage FT-S3 of W-192, item (2b), its first part: the baseline profile of the package check of `TableCore` and `ODECore` by
the owner of each inferred frame (E-581), and why the image grows with the check; `TraitBase` (traits §10.5); the option
`@trait_module surface = TraitBase` (traits §13); the check that stops at a declaration (traits §14.3; the design note,
rule 26); the measurement after (E-582). By one Opus agent, no further agent. **Not merged:** an Opus review follows.

| Repository | Branch | Head | Worktree |
|---|---|---|---|
| julia | `fts3` (base `next` 60bfafe97e) | see the results | `wt/fts3-julia` |
| TraitWorld | `fts3` (base `unified` 3e28b1c) | see the results | `wt/fts3-tw` |
| experiments | `fts3` (base `main` 6f1bd86) | this commit | `wt/fts3-root/experiments` (a root of its own for `run_all.sh`) |
| writeup | `fts3-writeup` (base `main` 6d641bb) | 0dffd4a (E-581, E-582 registered) | `wt/fts3-writeup` |
| TraitDifferentialEquations | `fts3`, unchanged but for its manifest (the library at `wt/fts3-tw`, not committed) | 21a5aa5 | `wt/fts3-tde` |

<!-- BASELINE -->

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`. The scripts resolve the
root as `wt/fts3-root`, which links every directory of the workspace (and `wt`) but `experiments`; each setting has a depot
of its own (`wt/fts3-depot-<setting>`).

| Script | What |
|---|---|
| `profile.sh <tag> [heads\|fts3]`, `profile.jl` | E-581, E-582: the package check of `TableCore` and `ODECore` in a session, a sampling profile at 5 ms with each sample at its innermost phase; each code instance of the closed check put to the owner of its method by its recorded self-time (read before `closed_drop!`, redefined in the script with its own body and a record first), each walked instance timed (a more specific `_walk_instance` that `invoke`s the original), the boundary hook timed apart and taken out of the frame it ran in; each sampled phase split by those proportions; Base's time by the function of Base the code outside Base called into, and the costliest calls into it |
| `image.sh <tag> [heads\|fts3]`, `image.jl`, `inspect.jl`, `inspect.sh` | E-581: the package's image with and without the check (precompiled twice, kept apart in `wt/fts3-images/`), each restored with `completeinfo` in a process of its own: its sections, its external code instances by owner and method, its own methods' instances (at a stand-in or not, with code or not), its back-edges, its residuals, relative sizes |
| `diag_leak.jl`, `diag_leak.sh` | which phase of the check leaves code at stand-ins in Julia's global cache |
| `forms.sh <tag>`, `forms.jl` | item 3: the uses of TableCore and ODECore outside the surface `TraitBase`, by kind, syntax form and name |
| `build.sh <label>` | build `wt/fts3-julia` |
| `check.sh <label> [corpus] [lib] [gate patterns…]` | the corpus (`-v`), the library's 26 files, the given gates, on the stage's trees |
| `gates.sh <label> [pattern…]` | every gate (no pattern) with the stage's gates |
| `suites.sh <label> [tde forks mbuilds]`, `m-builds.sh` | the ODE port's suite (`wt/fts3-tde`), the forks' session check (`env-forks`), the four programs trimmed (`env-demo`) |
| `gt39.sh <tag> [heads\|fts3…]`, `gt39.jl` | E-582: the precompile with and without the check, `TableCore` and `ODECore`, against the heads |
| `measure.sh <tag>` | E-582 in one job: two profiles on the stage's trees, then `gt39.sh` for both settings |
