# ended (E-1000): how much compiled code a session still ends

**The question** (the user, 2026-12-25): "In the complete demonstrator session, how much invalidations are we still seeing?"

**How:** `ended.jl` runs a session's inputs one by one and reads every code instance of the process after each: which were valid before the input and are not after it. `target`: the complete demonstration session with both builds (`../sc2/sessions/schema.jl`). `upstream`: CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5 (`../arch/dossier/session-plain.jl`). Julia 0b4faef7e2, TraitWorld 4e093c2; one process each, side by side. No prompt: the script has REPL loaded and gives a build the inputs itself.

## Results

| | target, product | target, `all` | target, mixed | upstream, v1.13.2 | upstream, product | upstream, `all` | upstream, mixed |
|---|---|---|---|---|---|---|---|
| ended by loading the packages | 531 | 496 | 496 | 1,877 | 2,063 | 1,994 | 2,028 |
| of these the compiler's own | 354 | 355 | 355 | 426 | 664 | 665 | 665 |
| in an image, and not valid on arrival | 49 | 49 | 49 | 7,094 | 7,018 | 1,109 | 1,109 |
| ended after the load, plain or facts code | 10 | 12 | 10 | 2 | 2 | 2 | 2 |
| ended after the load, answers of the check | 33 | 33 | 33 | – | – | – | – |
| compiling, all inputs | 6.7 s | 7.1 s | 7.3 s | 20.7 s | 20.9 s | 11.5 s | 11.6 s |
| **of it compiled again** | **0.18 s** | **0.18 s** | **0.23 s** | **8.1 s** | **8.3 s** | **0.33 s** | **0.41 s** |

(`logs/`; a load leaves about 115,500 valid instances in the target session's product setting, 171,000 under `all`.)

- **After the load, the demonstration session ends code at three inputs,** and each has its reason in what the user did or in the check:
  1. the right-hand side redefined: 6 instances, those that call it. Solving again compiles 0.14 to 0.16 s, all of it for the new definition;
  2. the trimmed build: 31 answers of the check, 24 of them ODECore's; 27 are made again in the same input. Why they end was not looked at;
  3. the schema made again with another field: 6 to 8, `main` and `analyze`, which read it.
- **What the load ends is mostly the compiler's own code,** by packages' methods of `promote_rule` and the like (open issue 323's pattern). It costs next to nothing: Julia runs its compiler in the world of the system image. Of 0.18 s compiled again in the target session, 14 ms are at `using`.
- After the quick build 1,026 to 1,096 instances are in the process that are not valid. They come with the build's own work; not looked at.
- E-547 counted 132 of the compiler's instances ended by CSV and DataFrames. This session loads two more packages, on another build.

## A build that crashed

The first run's trimmed build failed under `all` and mixed: `signal 11` in the build's process, in Colors' source. A second run built (`small` 10,430,984 bytes). The build's process is given the session's system image, `sysfacts`, without the setting (`TraitWorld/src/build.jl`, `_run_build`), so the packages' images do not fit and it starts from their sources. The first run was the first of its kind on this depot; the second found images. With the default image it builds too (10,227,392 bytes). That the crash is gone with the default image on a new depot is not shown.
