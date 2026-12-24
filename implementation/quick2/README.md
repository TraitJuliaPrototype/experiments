# E-978, stage quick: a binary in a second or two, for the work

The user, 2026-12-24: "As part of the session work, Try to figure out the quickest way to create a binary at the price of binary size and runtime speed if need be." The measurement this stage turns into a feature: [E-977](../quick/README.md). The bundle it uses: [E-975](../bin/README.md). The plan: `writeup/plans/2026-12-24-first-user-repairs.md` §5a. The change is in the library only (TraitWorld, branch `quick`, `src/quick.jl`); Julia is not changed.

**Build:** julia `next` 38e69505a4 (`wt/err-julia`), TraitWorld `quick` over `unified` cb300b1, experiments `quick` over `main` dc66e06f, the ports as merged with stage `sch`. The nodes were shared; each log starts with the load.

## 1. What decides, written before the first run

The program is the target session's (`../sch/sessions/target.jl`), typed at a real prompt.

| # | Point | Decided by |
|---|---|---|
| 1 | the first quick build of a session | within 5 s, from Enter to the prompt, on an idle share of a node, with the prepared image there; where the time goes, by a profile |
| 2 | a quick build after an edit of the right-hand side | within 2 s, the same |
| 3 | the first quick build of all, without a prepared image | it works and says so; its time is stated, no limit |
| 4 | right | text and both PNG files byte-equal to the session's and to the trimmed binary's; a wrong file and a missing file end with the trimmed binary's line and exit code; arguments with spaces, quotes and a leading `-` arrive as given; an uncaught error ends with a non-zero code and its message |
| 5 | nothing compiled at the first run | `--trace-compile` empty for the fully typed target program, with standard output a file, a pipe and a terminal |
| 6 | a stale prepared image is never used | tests that change a package's source, an extension's source, a preference, a version in the manifest, Julia; each must refuse the image |
| 7 | the prepared image is written once, whole or not at all | a job killed in the middle leaves nothing that is used and does not block the next; two asked for at once write one |
| 8 | a program not fully typed | builds, runs, and one line says that the trimmed build would refuse it; tested: no program is accepted without the line that the trimmed build's check refuses |
| 9 | with `bundle = true` | runs in E-975's namespace (`alone.sh`), where neither this Julia nor its depot is, with equal output |
| 10 | without `bundle` | nothing of Julia or the packages is copied |
| 11 | plain Julia | the same way tried on a plain program with no trait: works or not, stated; PackageCompiler's sysimage and app and `juliac` without trim, the same program, measured once |
| 12 | Rust, Swift, Mojo | what each does for the same need, from primary sources |
| 13 | gates n271, n272 | about a minute each; fail on 509b97d |

A missed point is written down as missed.

**What came out**

| # | Result | Number, log |
|---|---|---|
| 1 | **missed** | 8.1 s at the prompt (`session.log`, load 95 of 128); 7.7 s in a script (`times.log`, load 94). The check of `main` alone is 5.7 to 5.9 s (section 5) |
| 2 | met, just | 2.0 and 1.9 s at the prompt (`session.log`, load 95 of 128); 1.9 s in a script (`times.log`, load 94) |
| 3 | met | 14 to 16 s, said in one line; the image is written in 170 to 225 s beside it |
| 4 | met | `session.log`, `misc.log`. One difference: section 10, 6 |
| 5 | met | 0, 0, 0; the control sees 6 (`session.log`) |
| 6 | met | gate n272 |
| 7 | met | `writer.log` |
| 8 | met | `misc.log` (`loose`), gate n271 |
| 9 | met | `bundle.log`: needs `/bin/sh`, `dirname`, `readlink` of the system |
| 10 | met | `path.quick/` is 0.66 MB |
| 11 | done | section 7 |
| 12 | done | section 8 |
| 13 | met | section 12 |

## 2. What a user types and sees

```
julia> make_executable(main, "decay"; quick = true)
[ Info: decay is written in 2.0 s, for the work: it runs only with this Julia, <julia>/usr, and the depot <depot>. Without `quick` a build takes longer and the program is small and starts faster
"<directory>/decay"

julia> run(`./decay visit2.csv`)
low: c0 = 2.314, k = 0.078, after a day 0.38
high: c0 = 10.9, k = 0.1392, after a day 0.545
medium: c0 = 4.639, k = 0.1492, after a day 0.15
```

The first quick build of all adds: "An image of its packages is being written in the background, some minutes and 300 MB, to `<depot>/quick/v1.13` (delete it at any time): the next quick build that finds it is faster".

| | quick | trimmed | Log |
|---|---|---|---|
| the build, first of a session | 8.1 s | | `session.log` |
| the build, after an edit | 1.9 to 2.0 s | 31 s | the same |
| a whole run | 0.35 s | 0.10 s | the same |
| on disk | 0.66 MB, over an image of 348 MB | 10.1 MB | the same |

## 3. How it works

`src/quick.jl` (the build), `src/quick_program.jl` (included at the end of the program's module).

- **The program** is a script, `path`, and a directory beside it, `path.quick/`: the program's image (0.6 MB) and the list of what is loaded before it. The script starts this Julia's own `julia`. So nothing is compiled or linked for it, and no C compiler is needed: Julia links an image by the linker it brings.
- **The prepared image** holds Julia and the packages the program names, as one system image. It lies in `<depot>/quick/v1.13/<key>/`, 340 MB for the target program. A process of its own writes it: it survives the session, writes beside and renames, and holds a lock while it writes. A build that finds none goes over the packages' own images, says so, and starts the writer.
- **When it is worth its size:** where the packages' own images are over 50 MB. TraitWorld alone is not: a small program builds in 1.5 s without.
- **Never stale.** The image's record names each package it holds: its build, its image, its source. It is used only where a new process of this project would load each as that build. Julia's own rules decide that (`Base.locate_package`, `Base.stale_cachefile`): source files, extensions, preferences, versions, settings, processor. This Julia is named by its files, with their times.
- **What bounds the disk:** three images are kept, those used last. Deleting `<depot>/quick` is safe at any time; a program whose image is gone says "build it again".
- **The list of instances** comes from the check of `main`, which runs in the session while the image's process loads. Sent are those that the prepared image does not hold: 112 for the target program after an edit, of 7,900 reached.
- **The program's module is a module named `Main`** of its own, so names print as at the prompt.

Three things the check's list needed, each found by a trace of a run that was not empty:
- The build compiles printing once, at `IO`. A session compiles it for each type of stream. The list names the three types `stdout` has: a file, a pipe, a terminal.
- The build inlines calls that a session makes at run time. The list holds these callees too.
- The code of some of Julia's own functions ends when the packages are loaded (`_atexit`, `register_error_hint`). The prepared image compiles them again.

**A trap.** The first traces were empty for a wrong reason: the traced copy of the script stopped at an argument given twice. Each trace has a control now, a run that must compile something, and its exit code is checked.

## 4. Refuse, or say

The quick build says, in one line, what the trimmed build refuses; it does not refuse.
- It is the build used while working. A program that reads `stdin` line by line is not fully typed today (`misc.jl`, `loose`), and runs.
- The verdict is the trimmed build's own: the same check, with the same signatures beside the program. So a program is never accepted without the line where the trimmed build's check refuses it.
- Two ways to be misled are closed the same way, by a line. The program holds what is on disk; the check saw what the session has. Where a package or a file changed in between, the build names it.

## 5. Where the time goes

After an edit, in a script (`times.log`, load 94 of 128):

| Part | ms |
|---|---|
| the prepared image found and shown fresh, 63 packages | 22 |
| the check of `main` | 1,122 |
| its instances as statements: 7,907, of them 112 not in the prepared image | 123 |
| the image's process; it runs beside the check, and ends after the statements arrive | 820 to 880 without them, 950 to 960 with |
| of that, Julia's start on the prepared image | 265 |
| linked, written | 40 |

The first build of a session (`first.log`, load 49):

| Part | ms |
|---|---|
| the build's Base, read | 255 |
| the check | 5,710 to 5,860 |
| the check, where another program was checked before | 5,070 to 5,190 |
| the statements | 360 |

**The streams.** A check takes `stdout` as the session has it: a file, a pipe or a terminal. This misled in two ways.
- With files for `stdin` and `stdout` (a batch job), a program that reads `stdin` line by line was "fully typed", and the build refused it later. So `quick` accepted in silence what the trimmed build refuses (`streams.log`). Gate n271 found it: it passed with pipes and failed under the oracles.
- At a prompt the check reached how Julia reads what the terminal can do (`terminfo`, 1,550 instances), in a script not. A prepared image asked for by a script held none of them, and each edit at a prompt cost 1.0 s more (`session-2.log`).

The rule now: a program is checked together with its start (`Base.reinit_stdio`), which gives each stream every type a process can have. The trimmed build's check does the same (`_beside_main`, `src/build.jl`). It costs 0.8 s in a session's first check, where the session's streams are not a terminal. In a session at a prompt the statements to send fell from 1,661 to 112 (`prompt.log`).

**The first build of a session is missed, by the check of `main`.** The parts and what could be done are findings 796 to 798.

## 6. With `bundle = true`

`bundle.log`: a directory of 534 MB in 6.9 s, over the prepared image; 498 MB in 16.6 s over the packages' own images. In E-975's namespace, with no Julia and no depot, it runs with equal text and pictures; a missing file ends with exit 1. The system must have `/bin/sh`, `dirname`, `readlink` and `libtinfo`. Where it has no locale files, Julia prints "WARNING: failed to select UTF-8 encoding".

The compiler stays in the bundle. The check that nothing is compiled is of the trimmed build's Base, which replaces some of Base's methods. The quick program has Base's own, for which nothing proves it.

## 7. Plain Julia

The same way works on plain Julia v1.13.2, for the plain program of the same work (`../ux1/plain-program.jl`: CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5).

| Way | The build | On disk | A run | Log |
|---|---|---|---|---|
| this way, the packages' image without a trace | 440 s once, then 1.4 s | 1,076 MB, 0.4 MB | 9.0 s; 494 instances compiled | `plain-quick.log` |
| this way, with a trace of a run compiled in | 455 s once, then 1.4 s | 1,088 MB, 0.4 MB | 2.0 s; 26 compiled | `plain-quick.log` |
| PackageCompiler, a system image | 877 s | 1,129 MB | 3.5, then 2.3 s | `plain-sysimage.log` |
| PackageCompiler, an app | 2,156 s | 1,922 MB | 4.1, then 1.5 s | `plain-app.log` |
| `juliac`'s script, `--trim=no` | 497 s | 1,072 MB | 10.9, then 9.1 s | `plain-juliac.log` |

- The one second for the user's code is not ours alone.
- What plain Julia lacks is the list. Without a check, the instances come from running the program once and tracing it. A run on other data compiles what the trace did not see, and nothing says so.
- (`plain-quick.log` ends with some lines of an older run that wrote to the same file.)

## 8. Rust, Swift, Mojo

All three have two builds: one for the work, one to give away. In all three the fast one compiles the user's code with less optimization, over dependencies that are compiled once.

| | The build for the work | The dependencies | Source |
|---|---|---|---|
| Rust | `cargo build` is the `dev` profile: `opt-level = 0`, `incremental = true`, 256 code generation units; `release` has 3, false, 16 | compiled once into `target/`; "Incremental compilation is only used for workspace members and 'path' dependencies" | [Cargo, Profiles](https://doc.rust-lang.org/cargo/reference/profiles.html) |
| | faster still: the Cranelift code generator ("Faster code generation", "Worse runtime performance of the generated code"), another linker | | [Cargo, Optimizing Build Performance](https://doc.rust-lang.org/cargo/guide/build-performance.html) |
| Swift | `-Onone`: "meant for normal development. It performs minimal optimizations and preserves all debug info" | rebuilt by file, where what a file depends on changed; "The golden rule of dependency analysis is to be conservative" | [Swift, OptimizationTips](https://github.com/swiftlang/swift/blob/main/docs/OptimizationTips.rst), [DependencyAnalysis](https://github.com/swiftlang/swift/blob/main/docs/DependencyAnalysis.md) |
| Mojo | `mojo build -O0`; the default is `-O3` | `mojo precompile`: "A precompiled Mojo package is faster to build with compared to building it from source", "tied to the version of the compiler that produced it", "it includes only non-elaborated code" | [mojo build](https://mojolang.org/docs/cli/build), [mojo precompile](https://mojolang.org/docs/cli/precompile) (read 2026-12-24) |

What we take from them, and where we differ:
- The split is theirs: dependencies once, the user's code each time. Ours holds the dependencies' machine code, where Mojo's holds code before it is specialized.
- We do not lower the optimization: the user's code is a small part of the 1.5 s.
- Their fast build and their slow one accept the same programs. Ours says what the trimmed build refuses, in a line (section 4).

## 9. Limits

- **For the machine that built it.** Images are made for this processor. A quick bundle says so.
- **A system with `/bin/sh`, `dirname` and `readlink`,** for the script.
- **One prepared image for one set of packages.** A program that names one package more gets an image of its own.
- **One definition for each method.** Julia refuses to overwrite a method while it writes an image. The build takes the last definition of a signature. A constant computed between two definitions of a function is computed with the last one here, with the first one in the trimmed program. A definition that replaces only some of an earlier one's methods is refused by name.
- **A second program of the same packages** uses the same prepared image. What it reaches and the first one did not is compiled into its own image, in each build: 4.0 s for the first build of a session, 0.9 s after (`other.log`); its run compiles nothing.

## 10. Rule choices

1. `quick` says what the trimmed build refuses; it does not refuse.
2. `path` is a script; `path.quick/` holds the rest. A trimmed build at the same `path` removes it.
3. Prepared images: `<depot>/quick/v<version>/`, three kept, the least recently used go first, deleting is safe.
4. An image is written only where the packages' images are over 50 MB.
5. The program holds what is on disk. A difference from the session is said, not refused.
6. An error that leaves `main`: the trimmed program's line, exit 1, frames with `JULIA_BACKTRACE=1`. The text is the session's `showerror`. It differs where the trimmed one cannot print: a value of a user's type in an `Any` field prints whole, a `MethodError` has its candidates, hints are printed.
7. The compiler stays beside the program, in a bundle too.

## 11. Findings

Numbers from 796. Each row: what, its case, the proposal.

| ID | Finding |
|---|---|
| 796 | The check of the target program takes 5.1 s in each new session, with the compiler's own code compiled, and nothing of it is kept: closed inference starts from nothing (`first.log`). Proposal: keep a closed check's results of the packages beside their images, as §5b's order allows. |
| 797 | 0.6 to 0.7 s of a session's first check is Julia compiling the check's own code in the compiler (`first.log`, cold against warm). Only Julia's own image can hold it. Proposal: name it in Julia's precompile list. |
| 798 | A part of 797: the closures `handle1` in the closed inference are compiled for each type they capture, 85 ms each. Proposal: no specialization on what they capture. |
| 799 | A closed check reads `stdin`, `stdout`, `stderr` as the session has them. A program that reads `stdin` was fully typed where the session's streams are files, and the build refused it after that; `terminfo` was reached at a prompt only. Repaired for a build's check: the program's start is checked beside `main`. Open for `fully_typed(f)` asked by a user, and for `make_library`. Proposal: a check takes for each global that the start assigns the types the start gives it (`globals_at_startup`), in the compiler. |
| 800 | Loading TraitWorld ends code of Julia's own image: `register_error_hint`, `_atexit`, `_run_atexit_hook`, `setindex!(::IdDict, …)`. Each process that loads it compiles them again, 60 ms. The prepared image repairs it for quick programs only. The rule: memberships at `Callable`. |
| 801 | An instance can be in an image without machine code (`_methods_by_ftype`, `length(::Vector{Pair{Symbol,Any}})`). Then each process compiles it, and no package's image can hold its code; a system image can. Plain v1.13.2 has it too (`plain-show.log`: 46,873 of the 64,260 instances in its image). |
| 802 | Julia refuses to overwrite a method while it writes an image. So the quick program takes the last definition of each method; a constant computed between two definitions of a function can differ from the trimmed program's. |
| 803 | `show` of a type looks for an alias of every type inside it: 0.5 ms for an instance's signature. The build writes types itself. Plain v1.13.2 has it too (`plain-show.log`). |
| 804 | `make_executable`'s own code ended when packages were loaded, by one `sum` over values of an unknown type in `bundle.jl`. Repaired. |
| 805 | Cairo.jl holds paths of its libraries in deprecated constants. So a path found in an untrimmed image does not prove that the library is used; a quick bundle does not refuse them. |
| 806 | The background writer dies with its Slurm job, or with the login session where the system ends all of a user's processes. The next first build starts it again. |
| 807 | Stage err's error text and the quick program's differ where the trimmed one cannot print a value: a user's type in an `Any` field (`Empty(Dose(…))` against `Empty(Dose(1.0, "x"))`; `misc.log`). |

## 12. To run it

All through `tools-local/onnode.sh`, in a root as `wt/quick-root`.

| Script | What it does | Log |
|---|---|---|
| `session.sh` | the target session at a real prompt; quick against trimmed; what a run compiles | `logs/session.log` |
| `first.sh`, `first.jl` | the parts of a first build, with the compiler's own code compiled before and not | `logs/first.log` |
| `times.jl` | the parts of a build after an edit | `logs/times.log` |
| `misc.sh`, `misc.jl` | arguments, exit codes, errors, printing: quick against trimmed | `logs/misc.log` |
| `writer.sh` | a killed writer, two at once, a session that ends | `logs/writer.log` |
| `bundle.sh` | the bundle, alone | `logs/bundle.log` |
| `streams.jl` | the check of a program that reads `stdin`, with files for the streams; run it with `< /dev/null > file` | `logs/streams.log` |
| `other.jl` | a second program over the first one's image | `logs/other.log` |
| `plain.sh`, `plain.jl` | plain Julia, PackageCompiler, `juliac` without trim | `logs/plain-*.log` |

Gates: `../gates/n271_a_quick_binary.jl` (47 s), `../gates/n272_no_stale_image.jl` (3 s). Both fail on `unified` cb300b1 (`logs/gates-without.log`). The library's tests: `test/quick.jl`. Gate n36 counts the code of a build (`build.jl`, `bundle.jl`, `quick.jl`) as it counts the reports': it is in the library's image now, so that a first build starts at once, and it is not fully typed.

**The oracles** (`../oracle-runs/quick/*.counts`, `*.fails`; julia 38e69505a4, TraitWorld a36cf95): gates 261 of 263, lib 28 of 29, mbuilds and suites pass; what fails is known (n75, n130, `declsigs.jl`, E-373's 2 files).
