# b5s1: the verdict says whether an entry builds ahead (move 5, stage 1; E-939 to E-941)

The plan: `writeup/plans/2026-12-23-build-on-the-verdict.md` (design repository, branch `b5-design`), section 12. Its review:
`writeup/reviews/2026-12-23-build-on-the-verdict.md`.

- **Builds:** julia 21a661647d (`wt/t527-julia`, read only), TraitWorld 0624bcd (branch `b5s1`, off 014af5b), TraitTables e1ec1f4,
  TraitDifferentialEquations 21797a5. One run each, compute nodes, 4 cores, the engine compiled in (`../ne8/prefs-on`).
- **Library only:** `src/bounds_builds.jl`, compiled in with the engine. With the engine off, none of it is in the library.

## What it does

- **`builds_ahead(M)`:** the bounds check of a module's entries, and for each entry that passes one of three states.

| State | When |
|---|---|
| passes and builds | every call it makes into other owners' code builds with 0 errors, asked alone |
| passes, does not build ahead | one such call does not; the report names it and the call inside it that a build refuses |
| passes, unbacked | none fails, and one is at a type the entry leaves open, or splits over a trait's members: only a program's build answers it |

- **How a call is asked:** the closed check (`closed_check`) from that call alone, with the build's replacements of Base's methods.
  - A call at unions is asked at each combination, up to 16. A call at a type that is not concrete (`Any`) is asked at that type.
  - A declared function of another owner is asked too. A declaration types the call and says nothing of a build: `sprint(showerror, e)`
    was the case that showed it.
- **Asked once in a world,** kept with the world's verdicts. A new global or method makes a new world, and there the check and the answers are
  made again.
- **`program_report(main, argtypes; modules)`:** the program's own closed check, and beside it the entries it reaches, each with its
  verdict, and the modules it reaches that have no check. `promised(report)` is true only where the program is fully typed, every
  reached entry passes and builds, and no reached module is unchecked. The report says that its errors are the program's own check's.

## E-939: 31 written entries (`gaps_ahead.jl`, `logs/gaps_ahead-r2.log`)

Of the 28 that pass: 15 pass and build, 11 do not build, 2 are unbacked (`println` of a `Vector{Any}` and `@sync`: each splits over a
trait's members). The closed check of each entry whole gives the same for all: **0 differ**. 53 closed checks.

- The first form had one wrong answer, `caughtshow` as "builds": it did not ask declared functions at `Any`. Its log is not kept.

## E-940: the two cores (`cores_ahead.jl`, `logs/cores_ahead-r2.log`)

| Core | Entries | Pass and build | Pass, do not build | Pass, unbacked | Not yet | Refused | Check | Asking | Closed checks |
|---|---|---|---|---|---|---|---|---|---|
| TableCore | 21 | 10 | 0 | 2 | 6 | 3 | 2.1 s | **0.72 s** | 26 |
| ODECore | 154 | 62 | 0 | 18 | 63 | 11 | 7.6 s | **0.19 s** | 14 |

- **The cost:** 0.9 s for both. The first closed check of a process takes 7.0 s more, which compiles the check's own code; `fully_typed`
  runs the same code. Asked again in the same world: under 2 ms, 0 closed checks.
- **Built whole at example types** (b5's protocol: `Float64`, `Vector{Float64}`): of the 72 entries that pass and build, 49 build and 7 give
  no error and split over members; 16 cannot be asked (a box in the signature). None fails.
- **9 of the 72 call an operation or a declared function at an open value.** The member's method answers for itself (finding 593).

## E-941: the two programs (`program.jl`, `logs/program-*-r2.log`; as binaries: `n240.sh`, `logs/n240-*.log`)

**As they are, no entry of either program is checked:** neither core is in a fully typed mode (finding 591). With the core named in `modules`:

| Program | Its own check | Entries reached | Pass and build | Unbacked | Do not build | Not yet | Refused | Other modules reached, no check (methods) |
|---|---|---|---|---|---|---|---|---|
| table | 0 errors | 11 | 6 | 1 | 0 | 3 | 1 | CSVCore 17, TraitCSV 4, TraitTables 4 |
| ODE | 0 errors | 29 | 9 | 2 | 0 | 17 | 1 | TraitRodas 30, ForwardDiff 28, TraitDifferentialEquations 5, TraitIndexing 2 |

- The same entries as E-929's (11 and 29), and the same number that pass (7 and 11).
- **Neither build is promised by the packages' checks.** Both build with 0 errors by the program's own check.

## Gates

- **n239** (`../gates/n239_a_verdict_says_whether_it_builds.jl`, program `n239.jl`): OK, 40 checks. Its half on the cores is E-940.
- **n240** (`n240.sh`): OK for both programs. Images written with the engine compiled in, 0 errors, every reached entry named, no passed
  entry with an error, output equal to the session's. It is run by hand: it takes minutes and the demonstrators' environment.

## Checks

- **The oracles** (`../oracle-runs/b5s1/`, engine off): only known failures, the same failing items as `merge-t527-m1` in the corpus and
  the record; gates 231 of 232 (289 known).
- **The four trimmed builds with this library, engine off** (`mb.sh`, `logs/mb-*`): 0 errors, equal output and pictures.
- **Engine on:** `../ne10/logs/rows-b5s1.log`: 299 of 317; `table-b5s1.log`: PASS. As before the stage.

## Findings

- **591. Neither demonstrator's core is in a fully typed mode,** so no package check runs for either program. Every number about their
  entries is of a check asked by hand.
- **592. An entry that fails is "refused" or "not yet" depending on the packages loaded.** TableCore's `describe` is refused in the table's
  program and not yet where TraitDifferentialEquations is loaded: at `Any`, a call then has a method of an unchecked package too. No
  entry was seen to change between passing and not passing.
- **593. A member's method that is Julia's own has no row.** An entry calls an operation at an open value; where the member's method is
  Base's, no check asks whether it builds. The program's own check does. So "passes and builds" is a statement about the entry's own calls.
- **594. The answer cannot be made while an image is written.** It needs the build's replacements of Base's methods, and a process that writes
  an image does not read them (`_build_base`). So a package's image keeps the verdict without the answer, and the module's end does not
  report it: the author runs `builds_ahead(M)` in a session.

## Not checked

- Whether an image could hold the replacements, or the store the answers.
- The answer over packages whose verdict is kept in an image: the cores do not pass, so nothing of them is kept, and each report checks them again.
- An unbacked call that builds at every type (`length(::Vector{T})`) is not told from one that does not.
- A keyword method's body is another method than its entry; reached entries are matched by method, as in E-929, so their number is a lower count.
- Memory: the closed check kept for a program (`fully_typed` keeps one per entry signature) was not measured.

## How to run

`tools-local/onnode.sh -c 4 -m 32G -t 30:00 -- bash wt/b5s1-exp/implementation/b5s1/run.sh <script.jl> <label> [args]`, from the workspace. `program.jl`
takes `table` or `ode`.
