# The oracles: one script, one summary (W-195a)

The checks every stage and every merge runs, with no agent (the playbook §7, "Stages, reviews and merges"; the user,
2026-12-19: "Do all of this."). An agent reads `summary.md`, not the logs.

## How to run

From the workspace root, on the login node (the script submits itself to a compute node, partition `priority`, QoS
`standby`, and waits; `source env.sh` first):

```
experiments/tools/oracles/oracles.sh <julia tree> <label>            # the full matrix
experiments/tools/oracles/oracles.sh <julia tree> <label> --quick    # the corpus, the gates, the record oracle
experiments/tools/oracles/oracles.sh <julia tree> <label> gates base # some oracles only
```

- **Output:** `OUT` (default `experiments/implementation/oracle-runs/<label>`): `summary.md`, `verdicts.txt`, and per
  oracle `<oracle>.fails` (one line per failing item), `<oracle>.counts`, `<oracle>.done` and its logs.
- **The verdict line:** `PASS`, `KNOWN(<issues>)` (every failing item is a known exception) or `FAIL` (an item no
  exception names, or an oracle that did not finish), with its counts and seconds.
- **Restartable:** an oracle with `<oracle>.done` is not run again; run the same command again after a preemption.
  `FORCE=1` runs everything again.
- **Variables:** `LIB` (the library's tree, default `TraitWorld`), `TDE` (the ODE port's tree whose `Project.toml`
  names `../../TraitWorld`, default `wt/w195a-tde`), `VANILLA` (default `julia-vanilla`), `DEPOT` (a depot of the run's
  own, default `wt/oracles-depot-<tree>`), `CORES`, `MEM`, `TIME` (the job), `PAR` (gates side by side, default 4),
  `PARLIB` (2), `PARREC` (3), `RECORD_CASES` (a part of the fixed set), `ALL=1` (the stage gates marked `long`),
  `VANILLA_AGAIN=1` (Base's files on vanilla again), and the limits `TL_<ORACLE>` (seconds) and `ML_<ORACLE>` (GB):
  `CORPUS`, `GATE`, `LIB`, `TDE`, `FORKS`, `ND`, `MBUILDS`, `BASE`, `SCAN`, `RECORD`.
- **The experiments tree** is the one the script is in: its corpus, its gates and its probes run (a stage's worktree
  runs its own gates). The trimmed builds and the demo environment are the workspace's (`experiments/implementation/w166`,
  `w156/env_demo`).

## The oracles

| Oracle | What runs | A failing item |
|---|---|---|
| `corpus` | `implementation/must-refuse/run.jl -v` | a row `FAIL` or `XFAIL (<deviation>)` |
| `gates` | every gate in force (`implementation/gates/*.jl` but `util.jl`, its project by its header) and every stage gate (`stage_gates.txt`; `long` only with `ALL=1`), each a process, `PAR` at a time | a gate's exit not 0, or no `: OK` where the stage gate asks a verdict |
| `lib` | the library's 26 test files (its `runtests.jl`'s list), each in a process of its own | a file's exit not 0 |
| `suites` | the ODE port's `Pkg.test()`; the forks' `check_session.sh` (`env/forks`); NetworkDynamics' subset (`ndport/scripts/r3_nd_tests.jl`, `env/nd`) | no "tests passed"; no "check_session: pass"; a file with a failure or an error |
| `mbuilds` | the four trimmed builds (`mbuilds.sh`: table, report, plot, ode), each binary's output and PNG against a session's | errors, a binary that fails, an output or a PNG that differs |
| `base` | Base's `subtype`, `core`, `ambiguous`, `worlds`, `Compiler/inline`, `Compiler/inference` (`Base.runtests`, one core) and `detect_ambiguities(Base)`, against vanilla's, kept in `vanilla/base-<vanilla commit>.txt` | an exit status or counts other than vanilla's |
| `scan` | the φ-type scan (`implementation/c192/scan/run_scan.jl`): the corpus, the four programs' sessions and checks, the library's files | a `site` line |
| `record` | the record against the code (below), `record.sh` over `fixedset.txt` | a line in I1's direction |

- **Limits:** every run that can loop runs under `lim.sh` (a time and a memory limit; the session's processes'
  summed resident memory read every 2 s). A run killed at a limit is a failing item with its reason
  (`killed at the time limit (<s> s)`, `killed at the memory limit (<GB> GB, <MB>)`).
- **Known exceptions:** `known.txt`, `<oracle> <issue> <regular expression>`; each names its open issue, its deviation
  row or, where neither exists, the experiment that shows the item is no defect of the design. An exception that
  matched nothing is listed in the summary (it may be stale).
- **The groups** run side by side in one job: corpus and gates; lib and base; suites and mbuilds; scan and record.

## The record against the code (E-632)

For each code instance with a record of each inferred call (compiler §3.4), in a fixed set (`fixedset.txt`): the
corpus and its programs' checks, E-597's constant-frame rows and session programs, `TableCore`'s and `ODECore`'s
package checks, the probes of open issues 294 and 296 (`implementation/f294-review/`), of stage fc1's review
(`implementation/fc1-review/`, open issues 297 to 300) and of C-192 (`implementation/c192/`), and the four
demonstrators' sessions with the build's check of each `main`. Each case is a process (`session.jl`) with
`JULIA_RECORD_SESSION=1` (a session records every frame, plain code too) and the shadow log on.

- **(a) Sessions** (`recordcode.jl`): the session keeps every optimized code it makes (`jl_set_type_infer_preserve_ir`),
  and at its end every code instance with a record is read against its own optimized code, not its bits.
  - A dynamic call, on a path that returns, at a statement whose type is not `Union{}`: a generic call; an `:invoke` of
    an instance with no code; `_apply_iterate` of a function that is no builtin or at an argument that is no tuple,
    array or memory; `Core.invoke`, `_call_latest`, `invoke_in_world`.
  - It is placed at the row of the code as written that makes it: the statement's outermost frame (an inlined callee's
    call at the caller's row of that callee).
  - **In I1's direction** (a line, a FAIL unless known): `settled` (every row at the statement is settled with nothing
    below it), `raises` (the record names it only on a path that raises), `no row`, and `below` (an `:invoke` at a
    settled row with nothing below whose target's kept code dispatches on a path that returns, through its own
    `:invoke`s). The line gives the call's argument types, the rows (`pc:kind/flags/below`, `undecided` for
    `CRF_UNDECIDED`) and, for `below`, whether the invoked code is a target of the row and its bits.
  - **Not in I1's direction:** a dynamic call at an operation's row (compiler §2.7: "an operation's call on a value
    known by its trait" is no fault), counted; the other direction (a row left to dispatch where the code dispatches
    nothing), counted.
  - **Not read:** code the session did not make (a package image's, the system image's) has no kept code; counted.
- **(b) Checks:** the shadow log's reader 4 (`Compiler/src/recordshadow.jl`): every call the build's verifier names in a
  program's or a package's check, of every class, against the record's rows. A line in I1's direction is a FAIL unless
  known; its class (`why`) excuses nothing. The other direction (`record-only`) is counted per class.
- **It discriminates** (E-632): on julia `f294` 5ea522da68 (`wt/f294-julia-b`, the first version of open issue 294's
  rule) it fails at the abstract `@noinline` shape: `ft_S2`, `ft_S2n`, `ft_S2c`, `ft_C1`, `ft_C3` of
  `f294-review/p1b.jl` (`settled`: the record reads a fact, the code keeps a generic call), and at open issue 296's
  cycle (`p6b`'s `ftc`, `below`); on `next` b56b254372 none of these lines. On `next` its lines are open issues 299 and 308 (`known.txt`).

## Results

| Date | Run | Build | Time | Verdicts | Where |
|---|---|---|---|---|---|
| 2026-12-19 | the full matrix | `next` b56b254372, TraitWorld 929d206; 12 cores | 535 s | every oracle PASS or KNOWN (289, 299, 301, 304, 308, 309, the corpus's 5 rows, E-373, E-615) | `../../implementation/w195a/runs/full2-next/summary.md` |
| 2026-12-19 | `--quick` | the same | 560 s | corpus, gates, record KNOWN | `../../implementation/w195a/runs/quick-next/summary.md` |
| 2026-12-19 | the record oracle on four probes (open issues 294, 296) | julia `f294` 5ea522da68 (`wt/f294-julia-b`); `next` b56b254372 | 20 to 40 s | FAIL, 6 lines, the shapes above; on `next` KNOWN(299, 308) | `../../implementation/w195a/runs/disc2-f294b/`, `disc2-next/` |

The runs on the merged head: [`implementation/w195a/README.md`](../../implementation/w195a/README.md).
