# E-1029, stage tryit: the one session, for someone who has never seen it

**The aim:** a stranger sets up and sees the session of [the plan](../../../writeup/plans/2026-12-24-one-session.md) (a CSV file to a program) with one command. The pages and scripts are in the design repository, branch `tryit`:
- `TRY.md`, `writeup/intro/one-session.md`: the pages.
- `try/one-session.sh`: sets up and plays the session. `try/play.jl`: types it into a real prompt. `try/session/`: the session and its files.
- `try/pack.sh`, `try/env/`: make the archive.

**State:** done, and handed in. Nothing is published: `TRY.md`'s one command has nothing to download until the archive is a release asset under the tag and name that `one-session.sh` holds.

## 1. What a stranger sees

One clean run of `one-session.sh` (`logs/stranger.log`, `logs/stranger-times.tsv`): design repository 26842c8 (after it only the pages' numbers and one message changed); julia `next` ad32c3a416, TraitWorld eee5c84, TraitTables 1167d9a, TraitCSV 6e96d88, TraitMakie 54c8492, TraitDifferentialEquations aecc5dc; setting: product; node csp14c05, 8 cores, others' load 33, 2027-01-01 23:58. An empty home, an empty environment (HOME, PATH, TERM, URL), no network, the archive from a local address; `/p`, `/home`, `/tmp` empty but for the clone.

| What | Time |
|---|---|
| All | 205.1 s |
| Unpacking, and compiling 58 packages once (125 s by Pkg's count) | 154.6 s |
| The session, 28 inputs, with the start of Julia | 50.5 s |
| of it `make_executable` | 47.18 s |
| `using` the six packages | 0.88 s |
| the first load; the first histogram; the three fits | 0.11; 0.04; 0.49 s |
| the solve; the solve after the model's change; the plot again | 0.12; 0.15; 0.02 s |
| the program on the second file | 0.24 s |

- The download is not in these times: 476 MB.
- The home folder holds the clone and the one folder (1.9 GB); `/tmp` is empty. The program is 10.2 MB.
- **Started again after a cut** (`logs/restart.log`): half a download and a half-unpacked tree are finished, and a second `setup` does nothing.
- **A program to give away** (`logs/bundle.log`): `bundle = true` takes 55.3 s and writes 92 MB. It runs where there is no Julia (`logs/bundle-alone.log`).
- **What is compiled when** (`logs/traced.log`, `traced-compiled.txt`): 27 methods at `using`, 21 at the load, 19 at the fits, 3 at the solve, 4 after the change, 0 at the plot again, 142 in the session at `make_executable`.
- **Beside the session** (`logs/extra.log`): the quick build 6.3 s, its program 1.19 s to run; a small program 33.6 s to build and 0.08 s to run.
- **A package of one's own** (`logs/own-package.log`): `Pkg.add` through `start` works, and `--compile-by-facts=all` too.

## 2. The frictions

| What a stranger met | Cause | What was done |
|---|---|---|
| The script hung at the prompt | no `TERM` in the environment: the prompt has no marks to read | the player sets `TERM` for its prompt |
| TraitCSV did not compile, and `make_executable` raised `UndefVarError: _built_report` (`logs/stranger-images-in-the-archive.log`) | `make install` leaves out the juliac files that TraitWorld reads (finding 1295) | the pack copies them |
| The setup went on although a package had failed | `Pkg.precompile()` ends with 0 (1298) | the script loads the packages with `--compiled-modules=strict` and stops with the log |
| Compiled packages in the archive were rejected, or their build failed: `opening file "/mnt/…/build_errors.jl"` | TraitWorld's image names the folder it was made in, and has sources in two depots (1296) | the packages are compiled at the stranger's place, once; a copy of the files in the first depot |
| Without a network the setup stopped at the package registry (`logs/stranger-no-registry.log`) | Pkg (1298) | `JULIA_PKG_OFFLINE=true` in that step |
| One file in the home folder, `~/.fontconfig` | fontconfig, when its cache folder is missing | the folder is made before |
| After a failed build the script said the program was there | the script | it looks for the program, and stops |
| `bundle = true` ran 8.5 minutes and ended with signal 11 (`logs/extra.log`) | the packages' images were for one processor, a bundle is for all of the release's (1297; `logs/bundle-why.log`) | `start` compiles packages for all of them: 40 s more at the setup, and the bundle works |
| The pages' bundle command named a file that the session had made | the pages | another name |
| At the end the plots show the second file | the program writes them too | said in `TRY.md` |
| Build paths with the user's name in the images | a build writes its path into them | built at `/mnt` |

- **The signal 11:** I had attached a debugger to that process for some seconds, a minute before it ended. The cause in the log fits without it: a package that calls BLAS while it is read from source in such a process (`TraitWorld/src/build.jl`, the comment at `_run_build`). `logs/bundle-small-fails.log` is a smaller program on the same path, stopped by me after three minutes.
- **A first draft of the pages was wrong:** it said that a program without a schema is refused. `length` and `mean` of a column build; a program that groups is refused (`logs/no-schema-mean.log`, `logs/no-schema-refused.log`; 1299).
- **A wrong first guess** on TraitCSV: that the system image differs when make writes to a file. It differs a little, and that changes nothing here.

## 3. The archive

- 476,440,314 bytes, SHA-256 `021bf5575edd308f11b46e69538d7bd590a1cf9090c59e735559f21b03fe7978`, `trait-julia-ad32c3a416-linux-x86_64.tar.gz`. `one-session.sh` holds this sum: another archive needs its own.
- It was put together in steps while `pack.sh` was written. One run of the final `pack.sh` from start to end gives the same tree: `diff -rq` is empty (`logs/pack-from-start-to-end.log`). That archive has another sum, since tar writes the files' times.
- **Packing again at other package heads needs no build:** the `julia/` folder of the archive is an installed Julia that `pack.sh` takes. Then the new sum and, for another Julia, the new name go into `one-session.sh`.
- Julia is built for the release's four processor targets (`try/pack.sh`, head), at a neutral path.

## 4. How to run

- **The pack:** `try/pack.sh <installed Julia> <workspace> <output folder>`; `STEP=fetch` needs the network, `STEP=archive` cores.
- **The stranger:** `tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- stranger.sh <archive> <new scratch folder> [command]`.
- **More in the same place:** `again.sh <scratch folder> <command>`, with `bash /home/tests/extra-run.sh`, `traced.sh`, or the player on `bundle.jl`, `bundle-small.jl`.
- **The pages against the logs:** `check_pages.py <design repository> logs/*.log`: 136 lines, 0 in no log.

## 5. Not done

- No download from the real address: nothing is published.
- Not tried: a machine without `cc`, without fonts, another distribution, another processor than Zen 4.
- The library and Julia are unchanged: 1295 to 1299 are worked around in the pack and the script.
- `try/try.sh` (the December comparison) was not run again.
