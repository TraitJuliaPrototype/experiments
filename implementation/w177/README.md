# W-177: `try/try.sh` from fresh clones

The page [`TRY.md`](../../../TRY.md) and the script [`try/try.sh`](../../../try/try.sh) let a reader build the changed Julia and run the data session beside pandas and plain Julia.

## The run of 2026-12-05 (`try-fresh-2026-12-05.log`)

- The setting:
  - fresh clones from GitHub (`julia-trait-bound` 2ce58cd, TraitWorld 0f54043, forks a3a37d6) in a new directory;
  - a fresh Julia depot (`JULIA_DEPOT_PATH`), so every package came from the registry;
  - `PATCHED` set to the workspace's built `next` 7fdfa7e0f8, so Julia was neither cloned nor built;
  - juliaup's 1.13.2 and uv's pandas, as a reader would have them.
- On this shared machine, under `env.sh`'s limits (4 cores per job); `RUNS=2`; the others' load 6 to 7.
- Every step passed:
  - the clones;
  - instantiating and precompiling both environments (the forks' 42 packages in 92 s, upstream's 38 in 74 s);
  - the data;
  - the session in the three settings;
  - the summary.
- The first run of each setting was cold (pandas 2.17 s against 0.62 s, the forks 2.83 s against 2.38 s). With two runs the median took it in. The script now runs one warm-up session per setting that it does not count.

## Not tested

- Building Julia from the clone: `make` on a machine with Julia's build tools.
- Another machine or distribution, and macOS (the script says Linux on x86-64).

## The build from a fresh clone, on another machine (2026-12-06)

The step W-177 had not tested. The branch `next` cloned from GitHub (`--filter=blob:none`) into `wt/w177-clone`
(cb2b43514a); its dependencies fetched on the login node (`make -C deps getall`, `make -C stdlib getall`; the
compute nodes reach no network), then `make -j32` on a compute node (EPYC 9554): the build passes with
`sysfacts` (`build-clone-2026-12-06.tail.log`). On that build every gate (104 and 9) and the library's suite pass
(`gates-clone-2026-12-06.log`, `lib-clone-2026-12-06.log`). Not tested: `try.sh`'s other steps on a machine
without the workspace's depot, which need the network for packages and Python.

