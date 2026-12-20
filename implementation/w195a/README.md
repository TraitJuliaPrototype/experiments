# W-195a: the oracles in one script, run on the merged head (E-631, E-632)

The first part of [W-195](../../../writeup/record/todo.md): `experiments/tools/oracles/` ([its README](../../tools/oracles/README.md)),
run once in full and once `--quick` on `next` b56b254372, and the record-against-code oracle's discrimination between
julia `f294` 5ea522da68 and `next`. No rule of the design and no code of Julia or the library changed.

## How to run

```
experiments/tools/oracles/oracles.sh julia-next <label>            # OUT=<dir> DEPOT=wt/<depot> CORES=12 MEM=120G
experiments/tools/oracles/oracles.sh julia-next <label> --quick
RECORD_CASES="f294-p1b f294-p2 f294-p6b f294-p7" experiments/tools/oracles/oracles.sh wt/f294-julia-b <label> record
```

The scripts of these runs: `disc.sh` (the discrimination), `gates-again.sh`, `record-again.sh` (the oracles run again
after the tool's fixes below), `try1.sh`, `try2.sh` (first tries), `debug/typename.jl`; the probes of open issues 308
and 309: `probes/`.

## Results (2026-12-19; julia `next` b56b254372, vanilla 45b6d15e34, TraitWorld 929d206, TDE 21797a5, experiments `w195a`; csp14c01, QoS standby, 12 cores; one run each)

**The full run** (`runs/full2-next/`, `summary.md`, `verdicts.txt`): every oracle `PASS` or `KNOWN`.

| Oracle | Verdict | Counts | Seconds |
|---|---|---|---|
| corpus | KNOWN(C-184, T-193, T-195, T-200) | rows: 98 of 103 pass; the 5 expected failures | 94 |
| gates | KNOWN(289) | 165 passed, 1 failed (`n75_load_compiles`): 157 in force, 9 stage gates | 424 |
| lib | KNOWN(309) | 25 of 26 files, each alone; `declsigs.jl` fails alone ([open issue 309](../../../writeup/open-issues.md#5-implementation-and-measurements)) | 86 |
| suites | KNOWN(E-373) | the ODE port's tests pass; the forks: `check_session: pass`; NetworkDynamics: `diffusion_test` (1 fail, 1 error), `inhomogeneous_test` (1 error) | 178 |
| mbuilds | PASS | 4 builds, 0 errors, outputs equal, both PNGs equal | 230 |
| base | KNOWN(304) | as vanilla's but `ambiguous` (153 pass, 6 fail, 3 broken against 155, 0, 3) and `detect_ambiguities(Base)` 4 against 0 | 272 |
| scan | KNOWN(301, E-615) | sites: table 1, report 1 (`readtable`), ode 2 (`promote_type`), corpus, plot, lib 0 | 213 |
| record | KNOWN(299, 308) | 34 cases; (a) 108,059 recorded code instances read, 703 lines in I1's direction: 299 228, 308 475; (b) 463 checks, reader 4: 1,234 faults the verifier names, all named by the record, 4,470 the record names alone (4,446 past a row left to dispatch, open issue 286) | 223 |

- **The full run's time:** 535 s on one job for all eight oracles side by side (`full2-next/run.log`, "all done"); the
  gates and the record oracle were run again after the tool's fixes (424 s and 223 s, same log).
- **The quick run** (`runs/quick-next/`): corpus 144 s, gates 416 s and record side by side, 560 s in all ("all done",
  first line of `quick-next/run.log`); the same verdicts as the full run's three. The gates set its time.
- Base's files on vanilla: `../../tools/oracles/vanilla/base-45b6d15e34.txt`.

**The discrimination** (E-632; `runs/disc2-f294b/`, `runs/disc2-next/`; the probes of open issues 294 and 296):

| Build | Verdict | The lines |
|---|---|---|
| julia `f294` 5ea522da68 (`wt/f294-julia-b`) | FAIL, 6 unexpected | `settled`: `ft_S2`, `ft_S2n`, `ft_S2c`, `ft_C1`, `ft_C3` of `f294-review/p1b.jl` (the record a fact, the code a generic call of the `@noinline` callee at an abstract match); `below`: `p6b`'s `ftc` (open issue 296's cycle: `cb` dispatches `leaf`) |
| `next` b56b254372 | KNOWN(299, 308) | none of those; 97 lines in Base's code the probes' sessions compile (299, 308) |

## The findings (open issues)

- **[308](../../../writeup/open-issues.md#5-implementation-and-measurements):** the record reads settled calls the
  session's optimized code dispatches: (a) the code invokes the compileable instance of a `@nospecialize` method, not the
  row's target, and its code dispatches (253 lines; in fully typed code the bit misses it too: `probes/p308_nospecialize.jl`);
  (b) the inliner does not make what the record reads: `Core.typename` at a kind, a constant not put in place, a long
  splat, `Core.invoke` (215 lines; `probes/p308b_type_union.jl`); (c) a declared function's and a `Callable`'s call in a
  session (7).
- **[309](../../../writeup/open-issues.md#5-implementation-and-measurements):** the library's `declsigs.jl` passes only
  after the files before it.
- **Known as [299](../../../writeup/open-issues.md#5-implementation-and-measurements):** 228 lines, an `:invoke` of an
  instance with no code at a row written while it had none (`undecided`), or below such a row.

## The tool's own defects found by its first runs, fixed before the final ones

| Run | Defect | Fix |
|---|---|---|
| `full-next` | gates n72, n74, n79 find the workspace from their own path: run from a worktree of `experiments` they fail | the workspace's gates from the workspace's tree; a stage's new gate files from its own |
| `full-next` | Base's summary kept a time's minutes (`1m`) | the time stripped |
| `full2-next` (first gates) | a stage gate's line with a trailing blank, which `xargs -L` joins with the next: 7 of 9 stage gates did not run | no trailing blank (`runs/superseded/`) |
| `try2-next`, `rec2-next` | an argument's type read from the kept code's slots (`Any`); the oracle's own code read by itself; fc1-review's p11, which lays an earlier function over the build on purpose | the instance's signature; the oracle's code and Base's code specialized for it left out; p11 out of the fixed set |
| `full2-next` (first record) | "the invoked code is not a row's target" also where the invoke is inlined from a callee: 308's exception matched `p6b` on 5ea522da68 | the line says whether the invoked method has `@nospecialize` and where the invoke is inlined from; 308 (a) is that case |
