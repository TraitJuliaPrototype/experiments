# Review of stage m384 (finding 384): the probes

The review: `writeup/reviews/2026-12-22-m384.md`. Builds: julia `m384` 91711cfeda, `next` 4d0484c6b0, plain Julia v1.13.2 45b6d15e34; TraitWorld fcf25c3. Each script names its command at its top; the packages are in `pkgs/`.

| ID | question | scripts | logs |
|---|---|---|---|
| E-780 | is the kept list's layout right for every later insertion? Random lists of four kinds of instances (3 seeds, 200 methods each), then random insertions, checked against the index and a model after every step; the same with 8 threads at once; three images on each other | `run.sh`, `stress.jl` | `run-fix.log`, `run-next.log`, `run-fix-debug.log` (assertions on) |
| E-781 | does the stale value come from the lost instance? 360 callers in two images, four ways to change the callee | `run.sh`, `stale.jl` | the same |
| E-782 | what is Julia's shared empty memory in a trimmed binary? | `trimmed.sh`, `trimmed.jl` | `trimmed-next.log`, `trimmed-fix.log`, `trimmed-vanilla.log` |
| E-783 | a system image with instances at stand-ins, no `--trim`, and a package's image on it | `sysimage.sh`, `sysimage.jl` | `sysimage-fix.log` |
| E-784 | finding 402: the pair of types | `402.sh`, `could.jl`, `any.jl`, `any2.jl` | `402.log`, `could.log`, `could-next.log`, `any.log` |

Gates: `gates.sh` runs n160 (`gates-next.log`, `gates-fix.log`) and the new `../gates/n175_trimmed_shared_empty_memory.jl` (`gates-*-n175.log`; it fails on `next`, passes on the fix, on `next` for the control and on plain Julia). The n175 part of `gates-next.log` and `gates-fix.log` is an earlier draft's link error.

The first run of `run.sh` was stopped by its time limit: the probe made Julia compile a method per type. The logs are of the rewritten probe.
