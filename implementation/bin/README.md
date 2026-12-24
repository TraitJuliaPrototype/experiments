# E-975, stage bin: a program that can be given away

The finding it answers: 741 ([`../ux1/README.md`](../ux1/README.md), group F). The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §5. The change is in the library only: TraitWorld, branch `bin`, `src/bundle.jl` and the keyword `bundle`. Julia is not changed.

**Build:** julia `next` 62d9fc68ef (`wt/ops-julia2`), the ports as merged with stage `sch` (TraitCSV 46fa247, TraitTables 698cdcd, TraitMakie 7c6fdce, TraitDifferentialEquations 6dd0ccd). TraitWorld: the base is `unified` 76fc0f6, this stage's numbers are at `bin` 7c6168e. Every log begins with its node and time; `logs/builds.log` holds the heads.

## 1. The criterion, written before the first change

1. **It runs elsewhere.** The target session's program (`../sch/sessions/target.jl`) and the four demonstrators' programs (`../w135/apps`: table, report, plot, ode), built with `bundle = true`, run where neither Julia's trees nor any depot can be seen. Their output and PNG files are byte-equal to the session's.
   - The isolation is a mount namespace that holds the bundle, the input files and the system's C library, and nothing else; what it does not show is said.
   - The bundle is also copied to the local disk of another node and run there with no `JULIA_*` set.
   - *Sharpened:* it also runs where `JULIA_DEPOT_PATH` and `LD_LIBRARY_PATH` name other places, as on a cluster with modules.
   - *Sharpened:* it does not ask for the build machine's processor. What it asks for is stated.
2. **Size,** by library, against 343 MB. The aim is below 60 MB for the target program, fonts not counted. **Start** as before, 0.06 to 0.09 s.
3. **Refused at the build, by name:** a library that cannot be found; an artifact chosen when the program runs, or marked lazy and not installed; a library at a path of this machine.
4. **Without `bundle`** the build writes what it wrote before, byte-equal, plus one line at its end.
5. **A gate** (n270) with a small program and one JLL library, about a minute, that fails without the change; and the library's test.

## 2. The result

**Four of the five points are met. The size is missed:** the target program's bundle is 84 MB, not below 60 MB.

| # | Point | Outcome | Log |
|---|---|---|---|
| 1 | runs elsewhere, equal output | **met.** Seven runs of five programs. In a namespace that holds the bundle, the input, glibc and the system's fonts: exit 0, text and PNG files byte-equal to the session's | `logs/same-session.log`, `same-alone.log` |
| | on another node's own disk, with an empty environment | **met.** Byte-equal, nothing on standard error. No file under `/p` or `/home` is opened (`strace`) | `logs/same-other.log` |
| | with `JULIA_DEPOT_PATH=/nonexistent` and wrong libraries on `LD_LIBRARY_PATH` | **met**, the same | `logs/same-other.log` |
| | the processor | **stated, not solved for this Julia.** The workspace's Julia is built for znver4, so its programs need a znver4; the build says so. With the released Julia 1.13.2 the bundle holds code for any x86-64 | `logs/builds.log`, `released.log` |
| 2 | size | **missed: 83.7 MB**, against 365 MB of libraries that a run without a bundle opens here (ux1 counted 343 MB). The others: table 55, ode 57, plot 81, report 81 MB | `logs/sizes.log` |
| | start | **met:** 0.070 s for a whole run and 0.044 s to a refused file, against 0.085 and 0.057 s without a bundle (middle of 30, on a shared node) | `logs/start.log` |
| 3 | refused by name | **met:** each case in the library's test, and one build at a real prompt | `test/build.jl`, `logs/session.log` |
| 4 | without `bundle` as before | **met for the output, which is byte-equal.** The files cannot be compared byte for byte: two builds by the library before this stage differ from each other. The three files have 2,295 functions each and code of 1.06 MB, equal to 50 bytes | `logs/plain.log` |
| 5 | gate and test | **met:** n270 in 21 s, and it fails on 76fc0f6; `test/build.jl` 42 tests in 7 s | `../oracle-runs/bin/gates/`, `lib/`, `logs/n270-before.log` |

The target session itself, typed at a real prompt with `bundle = true` in its line of the binary, runs to its end, and the bundle it writes runs alone (`logs/session.log`, `session.sh`).

**What the isolation shows, and what it does not:**
- `alone.sh` makes a mount namespace (bubblewrap) with no network and an empty environment. What the program finds there is the bundle, its working directory, `/proc`, `/dev`, an empty `/tmp`, eight files of glibc, and with `FONTS=1` the directory `/usr/share/fonts`. There is no `/etc`, no locale, no home.
- `same.sh other` runs on another compute node with that node's whole system. `/p` is mounted there; the trace shows that it is not used.
- Both use the same kernel, glibc (2.34) and processor type as the build. Another distribution, an older glibc and another processor are not tested.
- **Without fonts** (`FONTS=0`) every program runs and its text is equal. The PNG files differ: Cairo draws with its built-in font (`logs/same-alone-nofonts.log`).

**Where 83.7 MB go** (`logs/sizes.log`):

| Part | MB |
|---|---|
| OpenBLAS, opened at the start of every program whether it uses it or not (791) | 34.7 |
| its Fortran libraries, `libgfortran` and `libquadmath` | 3.7 |
| Julia's other libraries (libstdc++ 2.9, libjulia-internal 2.9, blastrampoline 2.0, zstd, PCRE, GMP, MPFR, …) | 11.9 |
| the artifacts of the plot's JLL packages: 19.9 of libraries (harfbuzz, glib, cairo, X11, iconv, …), 3.8 of data | 23.7 |
| the program | 9.7 |

Without OpenBLAS and its Fortran libraries it is 45.3 MB. So the aim is within reach by one change, and that change is in Julia's standard library.

**The oracles** on julia 62d9fc68ef, TraitWorld 7c6168e, experiments b1760b8b (`../oracle-runs/bin/`): only known failures. Gates 256 of 258 (n75, n130); the library's tests 27 of 28 files (`declsigs.jl`); the four demonstrators' builds with 0 errors and equal output; the suites with nd's 2 known files (E-373).

## 3. What a user writes

```julia
make_executable(main, "decay"; bundle = true)
```

```
[ Info: decay/ holds bin/decay and all it uses, 84 MB; it runs on x86_64 Linux with glibc 2.34 or later, on processors with the instructions of znver4, for which this Julia is built
```

The directory `decay` is copied or packed as it is. `decay/bin/decay visit2.csv` runs it. With a released Julia the line ends after the glibc.

Without `bundle`, the build writes one file as before, and says:

```
[ Info: decay runs only with this Julia, <its directory> and the depot <its directory>; `bundle = true` writes a directory that runs without them
```

What cannot be bundled ends the build, and an earlier bundle stays as it is:

```
ERROR: BuildError: the program cannot be bundled: it uses what would be missing on another machine
  the library libfrob.so.2, which frob needs and which is neither this Julia's nor an artifact's
```

`make_library([f => (R, (A...))], "mylib"; bundle = true)` writes `mylib/lib/mylib.so` with all it uses beside it. A C program linked against it calls it where nothing else is (`logs/library.log`).

## 4. How it works

- **The layout** is an installed Julia's: `bin/`, `lib/` (and `lib/julia/` where this Julia has it), `share/julia/artifacts/<hash>/`. Julia's loader finds its parts there with no change.
- **What to take is read from the program.** Its image holds as text the name of each library it opens and the path of each `Artifacts.toml` it reads, and as 20 bytes the hash of each artifact chosen when it was compiled. Each library taken names those it needs in turn. No list of packages is consulted.
- **LLVM and the code generator are left out.** Julia's loader (`cli/loader_lib.c`) goes on without `libjulia-codegen` where the file is not there, and the runtime has stand-ins (`src/codegen-stubs.c`). Released Julia does the same. No change to Julia is needed.
- **Paths:** the program looks in `$ORIGIN/../lib`; each library in its own directory first, before `LD_LIBRARY_PATH`. The program's depot is the bundle's `share/julia`, whatever `JULIA_DEPOT_PATH` says.
- **Smaller:** libraries lose their debug information. Of a JLL package's artifact, what serves building against it or reading about it stays out (headers, static libraries, manuals, message catalogues).

**Two parts, for a program of another kind** (stage `quick`, E-977). `_collect_files(root, uses, strip)` copies into the directory `root` and gives the glibc that the files ask for. It knows nothing of how the program was built: `uses` lists names of libraries, directories of artifacts, and what is refused already (`_Uses`). `_uses_of_image` makes that list for a trimmed program. Another kind of program makes its own list, for instance from its modules.
- Every artifact in the list gets its directory, also one of which no file is opened or nothing is left to copy: a JLL package checks at its start that the directory is there.
- LLVM and the code generator are left out for every kind. A program that compiles when it runs has to add them.

**On the released Julia 1.13.2,** the same file `src/bundle.jl` bundles a small program that uses Julia's MPFR; it runs alone (`released.sh`, `logs/released.log`). It shows that the layout with `lib/julia` works, and that `-C sysimage` gives code for every x86-64 processor.

## 5. Prior art

| | What it does | What ours takes, and where it differs |
|---|---|---|
| [JuliaC.jl](https://github.com/JuliaLang/JuliaC.jl) (read at 16c180a: `src/bundling.jl`, `linking.jl`) | `--bundle` writes `bin`, `lib`, `share`; relative run paths; every artifact of the packages in the manifest, whole; every library of the standard library; removes LLVM and the code generator from a trimmed bundle; `--privatize` renames `libjulia` | The layout, the removal and the processor target are the same. Ours takes what the program names, not what the manifest lists; strips; refuses by name; needs no further package. It does not rename `libjulia` |
| [PackageCompiler.jl](https://github.com/JuliaLang/PackageCompiler.jl) (read at 9f4ba02: `create_app`, `bundle_artifacts`) | an app with a whole system image, all artifacts of the project, lazy ones by an option | The same differences |
| Rust | one file: "will link in all Rust and native dependencies, producing a single distributable binary"; the C runtime is dynamic by default on most targets, static with `crt-static` ([reference, linkage](https://doc.rust-lang.org/reference/linkage.html)) | glibc stays the system's, as here. One file is not open to us: Julia's runtime and the JLL packages' libraries come as shared libraries |
| Swift | `-static-stdlib` links the standard library, Foundation and Dispatch statically, and leaves other libraries dynamic ([forum, 5.3.1](https://forums.swift.org/t/static-linking-on-linux-in-swift-5-3-1/41989)); the [static Linux SDK](https://www.swift.org/documentation/articles/static-linux-getting-started.html) links everything against musl, and then `dlopen` does not work | `dlopen` is how a JLL package opens its libraries, so the second way is closed to us. The first is close to ours in what it promises |
| Mojo | `mojo build` compiles for the host's processor by default and leaves Python libraries to the target ([docs](https://mojolang.org/docs/cli/build.md)); users report that a moved binary misses `libKGENCompilerRTShared.so` ([forum](https://forum.modular.com/t/how-to-build-a-standalone-application/454)); no documented way to bundle was found | nothing to take |

## 6. Limits, and proposals for Julia

- **64-bit Linux only.** Elsewhere `bundle = true` is refused before the build. macOS and Windows need their own file formats and linkers.
- **glibc:** the target's must be at least the build machine's. The build names the version.
- **A bundled library beside another Julia in one process** is not separated from it (JuliaC's `--privatize` does that). It matters for `make_library` only.
- **Texts of the build machine stay in the program:** the source paths in its error traces. They are read by nobody but the reader of a trace.

**Proposals; Julia is not changed:**
1. **OpenBLAS is opened when it is first called** (791). Then a program that does not call it need not carry it: 84 MB become about 45 MB.
2. **An output processor target of its own** (792). `-C` sets the running process's processor and the output's together, so a Julia built for one machine cannot write a program for another. Without that change: the Julia that is released with the prototype is built with the `JULIA_CPU_TARGET` of the official binaries.

## 7. Findings

- **790.** TraitMakie draws text with the system's "Sans", so a plot differs between machines, and without fonts Cairo's built-in one is used. Proposal: the port carries its font, as CairoMakie and matplotlib do. Case: `logs/same-alone-nofonts.log`.
- **791.** Every program carries and opens OpenBLAS (34.7 MB of 84, 35 of 55 for the table program), because its JLL package opens it at the start. A program of the released Julia opens it too (`logs/released.log`). Proposal: §6.1. Case: `logs/sizes.log`.
- **792.** A program built by a Julia that was built with `-C native` runs only on that type of processor. The bundle's line says it; the build without a bundle does not. Proposal: §6.2. Case: `logs/builds.log`.
- **793.** Two builds of the same program differ in some bytes and in size (9,744,784 and 9,744,848 bytes), so a build cannot be checked against another's hash. Proposal: find what the order depends on before going public. Whether plain Julia has it is not checked. Case: `logs/plain.log`.
- **794.** The released Julia 1.13.2 refuses `--trim=safe` for a small program with `Libiconv_jll`: 7 unresolved calls under JLLWrappers' `__init__` (`unique!`). Ours builds it. Recorded only: a fact about the baseline. Case: `logs/released-jll.log`.

## 8. Rule choices

- **`path` is the directory;** the program is `path/bin/<name>`, the library `path/lib/<name>.so`. The call returns the program's path, as without `bundle`.
- **The default stays a single file** that needs this Julia: it is what one builds while working. The line at its end says so.
- **The target system gives glibc and the fonts,** and libstdc++ where its own is newer than Julia's (Julia's loader chooses). fontconfig's configuration is in the bundle.
- **Everything else is in the bundle or refused.** A library that is not Julia's, not an artifact's and not glibc's is refused; there is no list of exceptions. Any text of the program with the form of a library's file name (`lib….so…`) counts as a library it opens.
- **A lazy artifact** that is installed here and fixed when compiled is bundled. One not installed, or chosen when the program runs, is refused.
- **The bundle's own libraries and artifacts come first:** `LD_LIBRARY_PATH` and `JULIA_DEPOT_PATH` do not reach them.
- **Only an earlier bundle is replaced.** The bundle lists its own files in `share/julia/bundle.txt`. A directory that holds any other file is refused before the build, with that file's name: a program may have written its results beside itself.
- **The program keeps its symbols;** its libraries are stripped.
- **The processor** is that of this Julia's own system image, and the build says so where it is one type.

## 9. How to run

`j.sh` starts the stage's Julia. `builds.sh` builds the five programs, `same.sh session|alone|other` compares them, `plain.sh`, `sizes.sh`, `start.jl`, `library.sh`, `released.sh`, `session.sh` and `n270-before.sh` write the log of their name. All run through `tools-local/onnode.sh`.
