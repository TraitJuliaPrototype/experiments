# E-977, quick: the quickest way to a binary

The user, 2026-12-24: "As part of the session work, Try to figure out the quickest way to create a binary at the price of binary size and runtime speed if need be."

## 1. The question and what decides (written before the first run)

The program is the target session's (`../sch/sessions/target.jl`: a CSV file, two plots, a fit, an ODE). Today: `make_executable` takes 27 s after a check of 13 s, gives 9.5 MB beside 343 MB of libraries, and starts in 0.06 s.

| | Decided by |
|---|---|
| The aim | the first binary of a session within 5 s, one after an edit within 2 s |
| Right | text and PNGs equal to the session's; a wrong file ends as today's binary ends |
| Counted for each way | time to build, first and after an edit; size of all that must be given away; start-up; time of the run; what is prepared once, and when; whether a forgotten method can stop it at run time |
| Baseline | plain Julia: the same program as a package with its image, and `juliac --trim` |

## 2. The ways, from the least to the most done at the build

- **A. An image and a launcher.** The user's code is written as a package image on top of the packages' own images, which exist. Nothing is trimmed and Julia's compiler may stay beside it.
- **B. The same on one image of Julia and the packages,** written once per set of packages.
- **C. The trimmed build with less work:** no optimization, the check's answer taken from the session, a faster linker, code generation on several threads.
- **D. A build process that stays:** packages loaded, compiler warm, the packages' output kept; an edit costs the user's code only.
- **E. The packages' output kept as linkable pieces,** as Rust keeps a crate's.

## 3. The answer

**Do not trim. Write the user's code as a package image on one prepared image of Julia and the packages (B): about 1.2 s from the user's code to a program, against 25 to 30 s.** Text, error lines and both PNGs equal today's binary's, and the code is as optimized as a session's. The price is a directory of some 650 MB in place of a file, and 0.3 to 0.5 s for a run in place of 0.1 to 0.2 s. One image per set of packages is prepared beforehand, in minutes.

| Way | Build after an edit | Prepared once | Size | A run, start included | Log |
|---|---|---|---|---|---|
| today: trimmed | 25 to 30 s, after a first check of 5 s | nothing | 9.7 MB, and the libraries it opens | 0.11 to 0.18 s | `c0.log`, `c1.log` |
| **A.** image over the packages' images | 2.4 to 4.5 s | nothing | as B, not put together | 1.0 to 1.9 s | `a.log`, `norun.log` |
| **B.** image over one prepared image | **1.2 to 2.0 s**, of it the image 0.9 to 1.3 | 158 s, and 47 s for its list | 313 MB the prepared image, 1 MB the user's; libraries below | 0.27 to 0.44 s; as a directory of its own 0.39 to 0.53 | `b.log`, `norun.log`, `launch.log` |
| **C.** trimmed, no optimization (`-O0`) | 23.5 s | nothing | 10.8 MB | as today | `c1.log` |
| **C.** trimmed, one or eight threads for the machine code | 32.8 s, 24.3 s | nothing | 9.7 MB | as today | `c1.log` |

- **Why the trimmed build does not get much faster by doing less** (`c1.log`, sampled, one thread, 33 s): machine code 30 %, start and loading 17 %, inference 15 %, Julia's optimization 13 %, code for the process itself 10 %, the rest below 6 % each. No single part is worth leaving out. It compiles everything the program reaches again; B compiles the user's code alone.
- **The program need not be run at the build** (`norun.sh`). `precompile(main, (Vector{String},))` follows the types. With B three instances are left to the first run (0.14 s); with the program run at the build, none. They are left because an image is compiled by a session's rules, which leave some calls to dispatch. The check of `main` knows every instance a run can reach, so the image can be given that list.
- **It is a program of its own** (`launch.c`, `launch.sh`): a small C program loads the prepared image and the user's, both beside it. It ran with an empty environment, no depot and no home. The launcher takes 0.9 s to compile, and is the same for every program, so it needs no compiler at the user's.
- **D and E were not built.** D, a build process that stays, cannot save more than the start and the code for the process, about a quarter. E, the packages' output as linkable pieces, is the way to a *small* binary quickly, and is bounded by finding ftb's limits (`../ftb/README.md`: 2.1 times for the ODE program).

## 4. What it gives up

- **Size.** The prepared image 313 MB, the plotting libraries' artifacts about 140, LLVM 125 and the code generator 71, Julia's other libraries. The last two are not needed where nothing is compiled at run time; not tried.
- **No proof that nothing is missing.** With the compiler beside it, a forgotten method is compiled at run time, so the way works for code that is not fully typed too. Leaving the compiler out needs the check.
- **The source is in it** as far as Julia's images hold it.

## 5. The others

Rust has the same two builds: [`cargo build`](https://doc.rust-lang.org/cargo/reference/profiles.html) by the `dev` profile for the work, `--release` for what is given away; the dependencies are compiled once and kept for both. Here the quick way is the first, the trimmed one the second.

## 6. Limits

- One program, one machine, shared nodes at a load of 22 to 84 of 128 cores, two or three runs each. The preparation ran at load 63.
- The prepared image's list came from a run of this same program without its own functions. It should come from the packages' workloads; then more of the packages' code at the user's types may be left to the user's image.
- Julia's own libraries were still opened in the build tree (`launch-opens.txt`); bundling them is stage `bin`'s.
- The program is a package here. A session's definitions need the replay `make_executable` has.
- Plain Julia was not measured. Nothing in B rests on traits but the last point of §3: what `main` reaches is known by its types.

## 7. How to run

`prep.sh` makes the sources in `wt/quick-work`; then, each through `tools-local/onnode.sh -c 8 --`: `a.sh`, `b.sh`, `c0.sh` (keeps its driver, which `c1.sh` reads as `wt/quick-work/c-driver.jl`), `c1.sh`, `launch.sh`, `norun.sh`.
