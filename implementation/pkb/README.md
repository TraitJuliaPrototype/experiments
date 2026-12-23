# pkb: the check of a program's own modules at every build (findings 615, 618)

Heads: julia `next` 989ee30f56 (built at 43a229c634, which it equals but for an empty macro; `wt/ftb-julia2`), TraitWorld `unified` 5987069. Vanilla is v1.13.2. The stage's own head: TraitWorld `pkb` 8f5f4bb; Julia is unchanged.

## 1. The program's modules in a package (E-963)

*Written before the run.*

- **The question.** A module of a script is checked at every build, a package once, at its precompile. If the program's own modules are a package, and the build's
  script only loads it and names the entry, is a rebuild still slower than plain code's?
- **The programs** (`gen.py`, from `../ftb/p2`'s templates): the package `FTP<n>` of n blocks as before; the program's n modules in a second package, `FTA<n>`, which uses the first and adds
  its own members; a script of three lines. The plain twins are `PTP<n>` and `PTA<n>` in the same layout. The program with its modules in the script (`prog<n>.jl`) stands beside them.
- **What is timed** (`layout.sh`): sizes 4 and 16, three runs each, a process per step, one image thread, all side by side on one node.
  - *First build:* the precompile of the program's package, then the object. The images of the first package and the library are there already, their time given apart.
  - *Rebuild, nothing changed:* the precompile step again, which finds nothing to do, then the object.
  - *Rebuild after a one-line edit* in one function of the program's package: the precompile, then the object.
- **The criterion.** If a rebuild of the fully typed layout takes at most 1.5 times its plain twin on our Julia, the repeat is a matter of layout and guidance, and no mechanism is built for it.
  Judged on the whole rebuild, precompile and object, for both kinds of rebuild at both sizes. The twin on v1.13.2 is shown, not judged.

### Results

Seconds, the median of three runs, all on one node (csp14c13). The library is 8f5f4bb (`logs/layout-ba-after2.log`); vanilla's column is from the first run
(`logs/layout-main.log`, library 5987069, the same node under more load). Every build had 0 errors.

| size | step | typed: precompile + object = whole | plain twin, our Julia | typed / plain | plain twin, v1.13.2 |
|---|---|---|---|---|---|
| 4 | first build | 7.4 + 19.3 = 26.7 | 14.1 | 1.89 | 8.4 |
| 4 | rebuild, nothing changed | 0.3 + 19.1 = 19.4 | 13.7 | **1.42** | 7.9 |
| 4 | rebuild after a one-line edit | 7.1 + 18.6 = 25.7 | 14.0 | **1.84** | 8.4 |
| 16 | first build | 20.1 + 23.0 = 43.1 | 19.9 | 2.17 | 12.4 |
| 16 | rebuild, nothing changed | 0.3 + 22.5 = 22.7 | 19.2 | **1.18** | 11.7 |
| 16 | rebuild after a one-line edit | 19.1 + 22.1 = 41.2 | 19.4 | **2.12** | 12.2 |

The modules in the script: 29.4 s at 4 and 45.5 s at 16, at every build (before this stage 30.9 and 54.9).

- **The verdict.** With nothing changed the layout meets the criterion at both sizes. After an edit it fails at both. So layout removes the repeat only for a build that has nothing new to check.
- **What a one-line edit costs.** The whole package is checked again: of the 16 modules, 16 are checked (`logs/recheck-16.log`, the library's own lines), 0.7 to 0.9 s each, 1.5 s the first.
  The edit's precompile is as long as the first one (19.1 against 20.1 s).
- **Its shape.** At 1, 2, 4 and 16 modules the edit's precompile takes 4.2, 5.5, 7.1 and 19.1 s (`logs/layout-slope.log`, two runs at 1 and 2): about 3 s, and 1 s for each module of the *package*, whatever was edited.
- **With the bounds engine compiled in** (`logs/layout-engine.log`, one run each): 4.8, 6.5 and 9.9 s at 1, 4 and 16 modules, 0.34 s a module. The rebuild after an edit is then 32.2 s at 16, 1.66 times the plain twin.
- **The object itself** takes 5.7 s more than the plain twin's at size 4 and 3.6 s at 16. The library's load (1.5 s) and the script's three lines (3.7 against 0.9 s) are 4.3 s of it and do not grow with the program.

### Proposal for the edit (nothing is built)

1. *Guidance:* the unit checked again is the package, so a program that is edited often is cut into packages. From the slope, an edit in a package of one module costs 4.2 s of precompile in place of 19.1.
   That would be about 1.4 times the plain twin at size 16. It is an estimate: it leaves out the precompile of the packages that use the edited one, and no such layout was built.
2. *The bounds engine* takes the slope from 1.0 to 0.34 s a module. It is wanted for other reasons.
3. *Only if both do not do:* the check of a module whose source and whose dependencies' images are unchanged takes its verdict from the package's previous image. Julia writes a package's image from nothing, so this needs
   the previous image read while the new one is written. That is a mechanism with a soundness argument of its own (what a verdict rests on), and the first two should be measured before it.

## 2. What ends the check's own code at each `module … end` (finding 651)

- **It is ours, and it happens only where an image or an object is written.** In a session the check's code holds. In a trimmed build's process it was ended at every module's end, and compiled again at the next (`ends.jl`, `endsb.jl`; `logs/ends-build-before.log`).
- **The rule.** At a module's end `_drop_standin_code!` ends all code at a stand-in, so that the check leaves nothing in the world (traits §14.1). It asked whether a signature *names* a stand-in type at any depth.
- **Why it ended too much.** The check's own code makes a stand-in as a value, `ov[k] = OpaqueBits{k}`, so a build infers `setindex!(::Dict{Int64,Any}, ::Type{OpaqueBits{N}} where N, ::Int)`.
  Three such instances were ended, and with them their callers: `_walk_and_narrow!`, `_check_methods`, `check_fully_typed`, `_package_check_at_end`.
- **The repair** (`_at_standin`, TraitWorld `src/package.jl`): the check's stand-ins have a number. A signature that names only the family, its number a free variable, is the library's own code, and it stays.
- **What it gives** (three runs each, one node, `logs/layout-ba-before.log`, `logs/layout-ba-after.log`): the script of 16 modules 54.9 → 46.1 s, of 4 modules 30.9 → 29.1 s. Per module 1.57 → 0.96 s. Packages and sessions are as before.
- **What is left:** the first module's end takes 8 s, the check's code compiled once in the build's process; that is Julia's, whose object-writing process does not use the packages' native code. Then about 1 s a module, the check itself.
- **The bounds engine has the same fault** (finding 653, a proposal for stage chk1; `bounds.jl` is not changed here). `drop_code!` asks `CC.has_standin(mi.specTypes)` too. With `&& TW._at_standin(mi.specTypes)` beside it a module's end in a build
  takes 0.30 s in place of 0.94 (`logs/ends-engine-before.log`, `logs/ends-engine-proposal.log`; the one line was tried in a throwaway tree, no gate was run on it).

## 3. What the 53 MB of the object are (618; finding 652)

- **They are image data, not code.** The machine code is 0.70 MB in every layout. The data was 48.4 MB for the script, 11.0 for the package, 2.5 for the plain twin.
- **How it was found.** `imagedump.patch` (a measurement's change to Julia's `src/staticdata.c`, not on any branch) writes for each object of the image its bytes and what queued it first; `imagedump.sh` runs it, `owners.py` reads it.
- **They are the checks' own code instances.** 25,554 of the image's 30,054 code instances belonged to closed checks. Each holds its call record, and the records reach each other: `CallRow` memory alone was 16.8 MB (`logs/image-script-16-before.log`).
- **Why they were there.** A module's end discharges an obligation at a boundary (`readworld(::String)`) through `fully_typed`, and `fully_typed` *keeps* its check for the session's next call (`_CHECKS_KEPT`). Where an image is written there is no next call,
  and the image took the kept code. A package's own image did too: `FTP16`'s held 4,776 of them.
- **The repair** (`_drop_kept_checks!`, TraitWorld `src/fullytyped.jl`, called at a module's end where an image is written): the kept checks end there. A session keeps them, as before.

| | before | after | plain twin |
|---|---|---|---|
| the object, script, size 16 | 53.2 MB | 7.91 MB | 7.82 MB |
| the object, package, size 16 | 15.8 MB | 7.92 MB | 7.82 MB |
| the object, script, size 4 | 17.7 MB | 6.26 MB | 5.93 MB |
| the object, package, size 4 | 9.15 MB | 6.26 MB | 5.93 MB |
| `FTP16`'s package image | 17.8 MB | 2.89 MB | – |

- **Not taken up:** leaving the call record out of a trimmed image, in Julia. It was tried: before the repair it took the script's object from 53.2 to 16.2 MB, after it 8 to 10 KB. So Julia stays as it is.

## Findings

- **651** (repaired, 8f5f4bb): the end of a module's check ended the check's own compiled code in a process that writes an object.
- **652** (repaired, 8f5f4bb): the checks `fully_typed` keeps for a session went into every package image and object written after them.
- **653** (proposal, chk1): `Bounds.drop_code!` has 651's fault.
- **654** (open): a one-line edit in a fully typed package checks the whole package again; E-963's criterion fails there.

## Checks (TraitWorld 8f5f4bb on julia 989ee30f56)

- **Gate n255** (`../gates/n255_check_ends_its_own_code.jl`, its processes in `gate/`): fails on 5987069 (548 instances of checks in a package's image, 2,048 left in a build, the check's code ended at the first module's end), passes on 8f5f4bb.
- **The objects run** (`run_objects.sh`, `logs/run-objects-16.log`): the script's, the package's three and the plain twin's at size 16 print the same 32 lines.
- **The full oracles** (`../oracle-runs/pkb/`, with the `.done` marks and `verdicts.txt`): only known failures; mbuilds PASS; `sagc` is skipped, as Julia is unchanged.
- **The bounds engine on:** the rows 299 of 317 (FAIL F6A F6B P1 P2 YK, as before; `logs/engine-rows.log`), the table VERDICT PASS, 419 of 432 (`logs/engine-table.log`).
- **The trimmed builds** (`../ftb/logs/pkb-after.log`, three runs each, the node under load up to 66): hello0 10.9 to 11.8 s, hello 17.4 to 18.5, table 20.9 to 22.1, report 26.2 to 28.4, plot 24.5 to 26.5, ODE 26.4 to 26.9.
  Before, on another node: 10.7, 17.1, 20.1 to 20.4, 25.4 to 25.6, 23.8 to 23.9, 26.0 to 26.1. `hello0`, which has no library in it, moved too, so this is no comparison of the two; no arm of the old library stood beside it.
  These programs' own modules are packages already, and their objects' sizes are as before.
- **The random programs** (`logs/random.log`, `logs/random-interrupts.log`): as before. The known ones stay: memberships seed 3 wrong (616), one dispatch process ended by a segmentation fault (seeds 171 to 180, 617).

**Not checked:** a program cut into one package per module (the 1.4 is an estimate); the edit with the bounds engine more than once; the proposal for `bounds.jl` under any gate; what the smaller package images give at a load.
