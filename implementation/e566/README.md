# E-566: a CSV and DataFrames program on the trait forks, built ahead of time

The registry row: `writeup/record/experiments.md`, G-6. The open issue: 269 in `writeup/open-issues.md`.

The user's path (2026-12-08): "We first do everything in a session, then we write a function that takes a CSV
file name as argument, check it and make a binary."

## How to run

From the workspace root, on a compute node:

    tools-local/onnode.sh -c 8 -t 1:00:00 -- experiments/implementation/e566/run.sh <session|juliac|run|all>
    tools-local/onnode.sh -c 8 -t 1:00:00 -- experiments/implementation/e566/classify.sh

- `session.jl` is fed line by line to a REPL over `forks/env_forks`: the session's work, then two programs written at
  the prompt (`csvdf`, E-383's; `city_report`), `fully_typed` at each, `make_executable` of each.
- `run.sh juliac` builds each program's text (`prog/<name>.jl`, generated from `session.jl`) with `juliac --trim=safe`
  (`w166/build_c.sh`): the forks on `julia-next`, upstream on `julia-vanilla` (`forks/env_upstream`).
- `run.sh run` runs each binary built against the function run in a session; nothing to run while no program builds.
- `classify.jl` writes the whole program's run-time sites (`verify_main`) as `logs/sites-<name>.tsv`: the kind, the
  package of the site's file, the place, the call, the root cause. The tool for open issue 269's patterns.

## Results, 2026-12-08

`next` 7334021510, TraitWorld 209da1e, forks 2e48be9; vanilla v1.13.2; one thread; a compute node (load 50 to 100).

| Program | `fully_typed` (session) | Whole program's sites | `make_executable` | Verifier errors, forks | Upstream on vanilla |
|---|---|---|---|---|---|
| `csvdf`: read, size, sort, the first cell | 150 | 150 | refused, 150 calls | 800 | 766 |
| `city_report`: group, mean and count, sort | 307 (walk cut at 400 signatures) | 202 | refused, 309 calls | 1,019 | 971 |

The sites by package (`csvdf` / `city_report`): Base 103 / 107 (89 / 89 in `show.jl`), DataFrames 26 / 70, CSV 18 / 18,
the program 1 / 5. The patterns, with the proposals: open issue 269.

Logs: `logs/session.log` and `logs/repl.txt` (the REPL's transcript), `logs/juliac.log` and `logs/build/`,
`logs/classify.log`, `logs/sites-*.tsv`.
