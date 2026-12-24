# E-978, stage quick: a binary in a second or two, for the work

The user, 2026-12-24: "As part of the session work, Try to figure out the quickest way to create a binary at the price of binary size and runtime speed if need be." The measurement this stage turns into a feature: [E-977](../quick/README.md). The bundle it uses: [E-975](../bin/README.md). The plan: `writeup/plans/2026-12-24-first-user-repairs.md` §5a. The change is in the library only (TraitWorld, branch `quick`, `src/quick.jl`); Julia is not changed.

**Build:** julia `next` 62d9fc68ef (`wt/ops-julia2`), TraitWorld from `unified` 509b97d, experiments from `main` e4a0f6f8, the ports as merged with stage `sch`.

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

## 2. What a user types and sees

TODO-PASTE

## 3. How it works

`src/quick.jl` (the build), `src/quick_program.jl` (included at the end of the program's module).

- **The program** is a script, `path`, and a directory beside it, `path.quick/`: the program's image (0.6 MB) and the list of what is loaded before it. The script starts this Julia's own `julia`. So nothing is compiled or linked for it, and no C compiler is needed: Julia links an image by the linker it brings.
- **The prepared image** holds Julia and the packages the program names, as one system image. It lies in `<depot>/quick/v1.13/<key>/`, 340 MB for the target program. A process of its own writes it: it survives the session, writes beside and renames, and holds a lock while it writes. A build that finds none goes over the packages' own images, says so, and starts the writer.
- **When it is worth its size:** where the packages' own images are over 50 MB. TraitWorld alone is not: a small program builds in 1.5 s without.
- **Never stale.** The image's record names each package it holds: its build, its image, its source. It is used only where a new process of this project would load each as that build. Julia's own rules decide that (`Base.locate_package`, `Base.stale_cachefile`): source files, extensions, preferences, versions, settings, processor. This Julia is named by its files, with their times.
- **What bounds the disk:** three images are kept, those used last. Deleting `<depot>/quick` is safe at any time; a program whose image is gone says "build it again".
- **The list of instances** comes from the check of `main`, which runs in the session while the image's process loads. Sent are those that the prepared image does not hold: 75 to 90 for the target program after an edit, of 5,000 reached.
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

TODO-TIMES

**The first build of a session is missed, by the check of `main`.** The parts and what could be done are findings 797 and 798.

## 6. With `bundle = true`

TODO-BUNDLE

The compiler stays in the bundle. The check that nothing is compiled is of the trimmed build's Base, which replaces some of Base's methods. The quick program has Base's own, for which nothing proves it.

## 7. Plain Julia

TODO-PLAIN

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
- Their fast build refuses what the slow one refuses. Ours says it (section 4): Rust, Swift and Mojo have no program that runs and is not typed.

## 9. Limits

- **For the machine that built it.** Images are made for this processor. A quick bundle says so.
- **A system with `/bin/sh`, `dirname` and `readlink`,** for the script.
- **One prepared image for one set of packages.** A program that names one package more gets an image of its own.
- **One definition for each method.** Julia refuses to overwrite a method while it writes an image. The build takes the last definition of a signature. A constant computed between two definitions of a function is computed with the last one here, with the first one in the trimmed program. A definition that replaces only some of an earlier one's methods is refused by name.
- **A second program of the same packages** TODO-OTHER

## 10. Rule choices

1. `quick` says what the trimmed build refuses; it does not refuse.
2. `path` is a script; `path.quick/` holds the rest. A trimmed build at the same `path` removes it.
3. Prepared images: `<depot>/quick/v<version>/`, three kept, the least recently used go first, deleting is safe.
4. An image is written only where the packages' images are over 50 MB.
5. The program holds what is on disk. A difference from the session is said, not refused.
6. An error that leaves `main`: the trimmed program's line, exit 1, frames with `JULIA_BACKTRACE=1`. The text is the session's `showerror`. It differs where the trimmed one cannot print: a value of a user's type in an `Any` field prints whole, a `MethodError` has its candidates, hints are printed.
7. The compiler stays beside the program, in a bundle too.

## 11. Findings

TODO-FINDINGS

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
| `other.jl` | a second program over the first one's image | `logs/other.log` |
| `plain.sh`, `plain.jl` | plain Julia, PackageCompiler, `juliac` without trim | `logs/plain-*.log` |

Gates: `../gates/n271_a_quick_binary.jl`, `../gates/n272_no_stale_image.jl`. The library's tests: `test/quick.jl`.
