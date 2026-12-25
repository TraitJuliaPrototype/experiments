# whole: the session's packages through the check, whole (E-986)

Three trait modules lie between a CSV file and a picture: TraitTables' `TableCore`, TraitCSV's `CSVCore`, TraitMakie's `PlotCore`. This stage brings each through the package check whole, in `@enforce_fully_typed`, and measures what a user has of it. The plan: `writeup/plans/2026-12-24-one-session.md`, order 5.

**Base:** julia 42bb66d562 (`wt/decl-julia`, not changed; the stage's own is `wt/whole-julia`, two commits on it), TraitWorld b3ca75e, TraitTables 7b849fd, TraitCSV 266e15d, TraitMakie a133867, TraitDifferentialEquations 3618806. At the base 133 of the 152 entries of the three modules pass (`../decl/logs/path-c2-decl-tw.log`): TableCore 22 of 26, CSVCore 16 of 18, PlotCore 95 of 108.

# What decides, written before the first run

*Nothing in this section is changed after the first run on a changed port.*

"Engine on" is the bounds check compiled in (the library's preference `bounds_engine`). "Engine off" is what a user has by default.

1. **Whole.**
   - With the engine on, the three packages precompile with `@enforce_fully_typed @trait_module` in the three modules, and in any module the stage adds under them. Every entry passes. An entry taken out of the checked surface counts as missed, and is named with its reason.
   - With the engine off, the three packages precompile, load, pass their tests, and run the target session with the same output. No message appears that the base does not print.
2. **Assumptions.**
   - Every `@assume` of the three packages stands in one module, one per function of Cairo's that the port calls. At most 26.
   - Each runs in a test. `check_assumptions` answers `holds` for each; any other answer is listed.
3. **What a user gains or pays.** Base against stage, by turns, at least 5 runs each where a time is given, medians.
   - **The count that matters most:** the method instances that the target session compiles, of the three packages' own methods and of Base's methods at their types, although the packages were precompiled. *A gain:* at least a quarter fewer than at the base. *No gain:* less than a tenth fewer; then the README says so plainly, and why, by cause for each instance that is left. Between them: undecided.
   - Load of the three packages, the first table shown, the first histogram saved, the whole session without its builds: each at most 5 % slower than the base.
   - Precompilation of the three, engine off: at most 10 % slower. Engine on: given, no limit, for the check runs there.
   - The first check and the quick build: at most 5 % slower. The trimmed binary: 0 errors, size at most +1 %, its run at most 5 % slower.
4. **Stability.** After the three packages are loaded and have run once: InlineStrings, OffsetArrays, a fully typed package with a new cell type and column, and one with a new plot type, loaded in several orders. *Met:* no instance of the three packages' own code ends, in any order. One that ends is named with its cause. The base beside it.
5. **No regression.** The ports' tests pass. The demonstrators' four trimmed programs build with 0 errors and print the same. The pictures of the target session and of TraitMakie's test figures are equal to the base's, byte by byte.
6. **Ordinary code.** The public API is unchanged. A line that is there only for the check is counted and named: at most 5 outside the module of the assumptions.

# What decides the second part, written before its first run (2026-12-25)

*An addition. The section above is unchanged. A check that passed ends the run-time mode of its module's code (finding 908, decided by the main session). What it must reach:*

Engine on, stage against base, by turns, 5 runs, medians:
1. The first look, `describe`, the first save, data and solution drawn, the fits: each at most 10 % or 15 ms slower, whichever is more.
2. The quick build and the trimmed build: each at most 10 % slower. The quick binary's run: at most 10 % slower. The trimmed binary's size: at most 3 % larger, or this README says what the rest is.
3. The ports' tests pass with the engine on, TraitTables' `Vector{Any}` column included.
4. The verdicts of the four modules and the 118 lines of the five packages of stage comp are unchanged. New and touched gates pass, then the full gates once.

Precompilation with the engine on has no limit; the README says where the images' growth comes from.

# What was found

**The four modules pass whole, on 24 assumptions. With the engine on, every limit on a session's times is met; the largest cost left is the quick binary's run, +6.7 %, and a schema printed 46 ms later. A user gains nothing yet: with the check compiled in and its run-time mode ended, the session still compiles 23 instances of the packages' code, against 24 at the base. The one fewer comes from a repair of the library, not from typing. Being fully typed does not by itself save a user any compilation.**

- The count rests on the arm with the engine **on**. With the engine off the three modules are ordinary trait modules, so base and stage run equal code there. That row is a control: it cannot say anything about typing.
- Stability shows no gain from typing either: 0 instances end on the stage, and 0 at the base.
- The cost of the check is at precompilation and in the images: with the engine on, +19 to +111 % time, and images up to 3.4 times as large.

Heads: julia 2e14156bb7 (`wt/whole-julia`, from 42bb66d562), TraitWorld 0319498, TraitTables 658c5e6, TraitCSV 05013ee, TraitMakie 6f0beae, TraitDifferentialEquations 3618806 (unchanged), all on the branch `whole`. The first part was measured on julia 42bb66d562 and TraitWorld 745b1ad; a table says so where it is from there.

**After the merge with `next`** (stages `rec`, `ends`, `keep`) the heads are julia b64539c18c, TraitWorld d30f4a8 and the ports as above. What was run on them is in the next section. All other sections are of the heads before it.

## On the merged heads

julia b64539c18c (`next` 580bb7066a merged), TraitWorld d30f4a8 (`unified` 5df2936 merged), engine as named. "`next`" is the arm of `keep`'s trees with the ports as merged.

**The merge.** Julia merged without a conflict. In TraitWorld two places met:
- `buildbase.jl`: `keep` reads the build's files when the library's image is made. The names of the replaced functions (904) are noted there now.
- `fullytyped.jl`: the warning at an entry that passed stays removed (908).

| What ran | Result | Log |
|---|---|---|
| Verdicts, engine on | TableCore 26 of 26, CSVCore 18 of 18, PlotCore 108 of 108, Backend 24 of 24 | `logs/check-stage-on.log` |
| TraitArrayTools, engine on | 7 of 12, 5 "not yet"; the same on `next`. This stage did not type it | the same, `logs/check-next-on.log` |
| 907's case: CSVCore asked after TableCore, in one world | 18 of 18 | `logs/order-stage-on.log` |
| Gates | 294 pass, 2 fail: n75 and n130, known | `../oracle-runs/whole3/gates.*` |
| Corpus; the library's tests | 366 of 484, 118 known; 28 of 29, `declsigs.jl` known | `../oracle-runs/whole3/{corpus,lib}.*` |
| Base, scan, record, the ecosystem's suites | the failing items are `keep`'s, line by line | `../oracle-runs/whole3/*.fails` |
| Trimmed builds; the C analyzer | 4 programs, 0 errors, output and pictures equal; 14 files, 0 findings | `../oracle-runs/whole3/{mbuilds,sagc}.*` |
| comp, against `../rec/logs/comp` | every verdict, build and test the same. Different: times, and how many compiled instances an image holds | `logs/comp3/` |
| The ports' tests, engine on and off | all pass | `logs/ports-*-stage-*.log` |
| A verdict with kept code against one from nothing | 0 of 460 differ with the engine on, 0 of 215 with it off | `logs/kept-stage-{on,off}.log` |
| The first check of a new session, 5 by turns | `next` 2.14 to 2.21 s, stage 2.21 to 2.25 s | `logs/first-off.log` |
| The first quick binary, 5 by turns | `next` 3.73 to 3.93 s, stage 3.81 to 4.04 s | the same |
| The target session, 3 by turns, engine off, store on | 0 errors, pictures equal; the quick build 4.16 → 4.28 s, the trimmed build 41.3 → 41.8 s, its size +0.1 % | `logs/times-merged-off.txt`, `logs/merged2/` |
| The same, engine on, store off | 0 errors, pictures equal; the first look, `describe`, the fits and data and solution within 3 ms; the quick build +3.5 %, its run +5.2 %, the trimmed size +0.9 % | `logs/times-merged-on.txt`, `logs/merged0/` |
| The count, engine on | 20 → 19: 5 own, 15 → 14 of Base's | `logs/merged/*-compiled.tsv` |

- **The first check is a little above the 1.95 to 2.13 s that `keep` names,** for `next` as for the stage. The node was two thirds full. On a fuller one both arms took 2.3 to 2.7 s (`logs/first-off-loaded.log`).
- **The first save** in the set with the store off is 108 → 127 ms, 4 ms over the second part's limit. Its three runs are 84, 127 and 172 ms. In the two other sets it is 111 → 107 and 105 → 115 ms. So no loss is shown, and none is excluded.
- **"The schema, printed" is equal now** (127 and 127 ms). The 46 ms of the section below are gone.
- **The count's one fewer is `isempty(::Vector{Column})` again.** No gain from typing.

**The comparison with kept code** (`kept.sh`, `probes/kept.jl`):
- One session asks and leaves its image (17 MB, about 5600 instances, code of all four modules in it). A second session loads the image and asks the same. A third process keeps nothing. The second and third are compared.
- Asked: the bounds verdict of each of the 176 entries (engine on), the closed check of each module, and `fully_typed` at the 280 (engine off: 211) concrete signatures that the images hold.
- Neither a verdict, nor a refused call, nor a text differs.
- A first run compared nothing: the workspace's `env.sh` turns the store off, and no image was loaded. The probe says which image it loaded, and the script calls the run void where there is none.
- **What it does not show:** no edit is made between the sessions. `keep`'s own comparisons do that, on other programs.

**A set of sessions that is not used** (`logs/unequal-stores/`): the stage's quick build took 6.4 s against 4.1 s. The two depots held different images of checks. With both stores filled alike the difference is gone. It led to finding 980.

**Two findings about `next`, not repaired here:**
- **980** **A session at a prompt never leaves what its checks found for the next one.** After the same program a script leaves one image, a prompt none (`left.sh`, `logs/left-{next,stage}-off.log`).
  - The cause: at a prompt `Dates` is loaded from its image, but it is not in `Base.loaded_modules`. The kept code names `Dates`. `packages_of` in `base/sessionstore.jl` then answers `nothing` for the whole list, and nothing is saved or said.
  - What it costs: a quick build in the target session takes 4.2 s with the image (`logs/merged2/`, engine off). Without one it takes 7.1 to 7.7 s (medians of `next`, `logs/merged/` and `logs/merged0/`, engine on). So `keep`'s gain reaches a user at a prompt only after a script has filled the store.
  - Proposal: ask `Base.loaded_precompiles` too for a standard library. The writer can require it by its name.
  - The store across sessions asks the same function, so it may lose lists in the same way. Not looked at.
- **981** **Julia's display of a `Vector{ColSummary}` takes 382 to 415 ms to compile on `next` and the stage, and 154 ms on the base before `rec`, `ends` and `keep`** (`describe.sh`, `logs/describe.log`). `describe` at a prompt goes from about 0.19 to 0.38 s, engine on or off, store on or off. Which of the three stages brought it was not looked for.

## The criteria of the first part

| Criterion | Verdict | What |
|---|---|---|
| 1. Whole | **Missed by two entries** | TableCore 26 of 26, CSVCore 18 of 18, PlotCore 108 of 108, the new Backend 24 of 24 (`logs/check-stage-on.log`). `select` and `dropmissing` left the checked module (finding 910); they had not passed at the base. Engine off: tests, session and output as the base. |
| 2. Assumptions | Met | 24, in one module, each run by a test, each `holds` (`logs/ports-TraitMakie-stage-{off,on}.log`). |
| 3. The count | **No gain** | Engine on: 24 → 23 on the final build (24 → 29 before finding 908 was repaired). Engine off, a control: 24 → 23. Below. |
| 3. Times, engine off | Met, with one exception to read with care | Below. The quick binary's first run inside the session is 1034 → 1392 ms; it has no limit of its own above. The first check was not timed alone: it is part of the quick build. |
| 4. Stability | Met | 0 of the packages' own instances end, in 10 orders, engine off and on. The base: 0 too. |
| 5. No regression | Engine off met; engine on **missed at first**, met since 908 | Engine on, one testset of TraitTables stopped at a `Vector{Any}` column (finding 906). It passes now. The trimmed programs and the pictures are equal. |
| 6. Ordinary code | Met | API unchanged; 5 lines outside the assumptions' module are there only for the check. Below. |

## The criteria of the second part

Engine on, 5 sessions by turns, medians, on the final build (`logs/times2-on.txt`):

| | base | stage | | limit | |
|---|---|---|---|---|---|
| load, to the first look | 185 ms | 184 ms | −1 ms | 10 % or 15 ms | met |
| `describe` | 188 ms | 190 ms | +2 ms | the same | met |
| the first save | 92 ms | 98 ms | +6 ms | the same | met |
| data and solution, drawn | 147 ms | 146 ms | −1 ms | the same | met |
| the fits | 515 ms | 511 ms | −4 ms | the same | met |
| the quick build | 9022 ms | 8836 ms | −2.1 % | 10 % | met |
| the trimmed build | 41990 ms | 42072 ms | +0.2 % | 10 % | met |
| the quick binary's run | 360.7 ms | 384.8 ms | +6.7 % | 10 % | met |
| the trimmed binary's size | 10459 kB | 10542 kB | +0.8 % | 3 % | met |

- **The quick binary's run is slower by 6.7 %** (5.9 % in the set before, `logs/before-unlink/`). It is within the limit. Its cause was not looked for.
- **"The schema, printed" is slower: 118 → 164 ms.** It has no limit above, and it was so in every set. The cause was not located. The traced session of the stage compiles two instances of Julia's own compiler that the base's does not; they may be it.
- The ports' tests pass, engine on and off, the `Vector{Any}` column included (`logs/ports-*-stage-*.log`): met.
- The verdicts of the four modules are as before: 26, 18, 108 and 24, all pass (`logs/check-stage-on.log`): met.
- The 118 lines of stage comp are unchanged, their times aside (`logs/comp2/run.out`, on TraitWorld f3c2121): met.
- **Gates.** The new and touched ones pass on the final build (n294 to n297, n261, n36). The full gates ran once, on TraitWorld f3c2121, one commit before the final one: 278 pass, 3 fail (`../oracle-runs/whole2/`). n75 and n130 are known. **n36 was new:** `_compile_ahead!` had left the deep class. The last commit repairs it, and n36 passes on it. The full gates were not run again on that commit. The library's own tests there: 28 of 29, `declsigs.jl` known. The corpus: 366 of 484, the rest expected.

## What was built in the second part: a check that passed ends the mode (908)

**The rule.** Full typing is a property of the package, settled at its check. A session does not ask again.
- When a module's check passes, the module is *settled*. Its code is compiled without the call that asks at run time.
- The mark of the mode stays. A build and a later check read it as before.
- A module whose check did not pass, or did not run, keeps the mode. So does a method with its own `@enforce_fully_typed`.
- A submodule is settled by its own check, not by its parent's.

**A method defined in a checked module after its check** (in a session that loaded its image, too):
- an entry is checked where it is defined; if that check passes, it is settled;
- a method that no entry reaches is not checked. It asks when it runs, and raises at an undeclared type.

Cases: gates n294 (with the package `probes/Settled` and its image) and n261 (`../chk2/warns.jl`).

**What is lost:**
- A session no longer raises `NotFullyTypedError` when an entry that passed is called at an undeclared type (traits §14, rule 18). `describe` of a `Vector{Any}` column runs, as at the base.
- The warning that such an entry gave once in a session is gone as well.
- A build still refuses both.

**The code:** julia 5fe22696f9 (a bit on the module, a bit on a method defined later, and the compiler reads them), TraitWorld cc49322 to 0319498.

## What still asked at the first save

Found with a backtrace at each call of the hook (`who.sh`, `logs/who-px-on.log`), in the arm `px`, the proxy of the first part.
- **Ten calls: 5 at the first save, 5 at data and solution.** They come from `datalimits`, `refresh!`, `draw!` and `drawsample!`, at `Hist`, `Bars`, `Scatter` and `Lines`. The first one takes 0.73 s.
- **The cause.** `@implement` compiles a member's code ahead, in the module's body. The module's check runs at the module's end. So that code was compiled while the mode was still on, and the image kept it.
- **The repair.** A module in a mode compiles ahead after its check. Code that the check's own questions compiled with the call in it is ended and unlinked.
- **On the final build the target session reaches the hook 0 times** (`logs/who-stage-on.log`).

**The fits and the quick binary's run had another cause.** No hook is reached in the fits (`logs/who-px-on.log`).
- **`px`'s quick build of 17.1 s, and most of its binary's 2.2 s, are a cold cache.** The first quick build after a package or julia changed writes a prepared image in the background. Until that image exists, a quick build takes about 17 s. On the stage its binary's run then takes 1.2 to 1.5 s, and 0.4 s once the image is there (`logs/cold/`).
- **A rest is not explained.** In the one session of `px` whose quick build was fast (8.8 s), the binary's run still took 1.0 s, against 0.36 s at the base (`logs/first/px-on-5.log`). On the final build it takes 0.38 s, so it was not followed further.
- The fits of `px` were slower because that arm did not run by turns with the others. By turns they are equal.

Two more things came up on the way, and are repaired:
- **The trimmed binary had grown by 17 %.** A trimmed image kept results of inference beside its code. They are dropped now (julia 2e14156bb7).
- **Julia's own code at a package's types**, such as `push!(::Vector{Axis}, ::Axis)`, was missing from the image when the check's questions had inferred it first. It is ended with the check now, so the workload infers it for the image (TraitWorld f3c2121).

## Where the images' growth comes from

`image.sh`, `logs/image.log`, engine on (TraitWorld cc49322; the final sizes differ by at most 3 kB):

| | base | stage | stage, without the check's kept result |
|---|---|---|---|
| TraitTables | 3242 kB | 10529 kB | 4457 kB |
| TraitCSV | 1265 kB | 1431 kB | not measured |
| TraitMakie | 5056 kB | 17387 kB | not measured |

- **TraitTables: 6.1 of the 7.3 MB is the check's kept result.** It holds 32971 questions with their answers, 20673 of them method lookups. The other 1.2 MB is data too, and was not split further.
- The compiled code did not grow: 274 kB in all three.
- TraitMakie keeps 17103 questions. Its growth could not be split: without TraitTables' kept result it does not pass ("not yet").

## How each entry was brought through

| Entries at the base | What was done |
|---|---|
| PlotCore, 13: calls of Cairo | The calls go through a new module `Backend` (`TraitMakie/src/Backend.jl`): one function per function of Cairo's, each one `@assume` with its result. |
| TableCore, `typetext`, `celltypetext` | `typetext` called itself at an argument typed `Type`, which the check refuses (finding 911). It is one method without the recursion now. |
| TableCore, `select`, `dropmissing` | Their result's type is computed from the schema. No signature can say that today (finding 910). They moved to the ordinary layer, `TraitTables.jl`, next to `t.conc`, which does the same. What they call, `pick` and `takecomplete`, is checked. |
| TableCore, `takepresent` | A helper of `dropmissing` whose result was not declared by its code. It takes the column and converts it to the type without `Missing`. |
| CSVCore, 2 | They waited for TableCore's verdicts, and pass with it. Only the mode line changed. |

Three small repairs in the library (findings 902 to 904), 4 files, +45 −1 lines.

**A cost of `takepresent`'s form:** `dropmissing` on 10^6 rows allocates 31.4 → 40.0 MB; its time is 8.2 → 8.7 ms (the least of 7 calls, one process each, `logs/drop-{base,stage}-off.log`). The original loop is refused. `probes/present.jl` lists the ways that were tried (`logs/present-stage-on.log`).

**Lines only for the check, outside `Backend`:** 5.
- `check = bounds` on the mode line of TableCore, CSVCore and PlotCore: 3.
- `public pick, takecomplete` in TableCore: 1.
- `String(…)` around `string(S)` in `typetext`: 1. The value is a `String` already, but Base states only `AbstractString` for it. Without the line the entry is refused (`logs/string-once-px-on.log`).

`typetext` and `takepresent` were rewritten so that they pass. They are ordinary code, but the check is why they changed.

## What the verdicts rest on

- **24 assumptions**, all about Cairo.
- **33 calls that rest on undeclared code of Base**: TableCore 10, CSVCore 7, PlotCore 16. For 18 of them (2 and 16) Base has no method at some type (`logs/ports-*-stage-on.log`). Most are `convert` inside `setproperty!`. The check counts them and passes. They are not assumptions, and no test asks them. "A small auditable set of assumptions" holds for Cairo, not yet for Base.

## The count: what the session compiles although the packages were precompiled

The target session, before its builds (`probes/classify.jl`, `logs/session/<arm>-compiled.tsv`; one traced session per arm, on the final build with warm images; the engine-off and proxy arms are on TraitWorld f3c2121 or before):

| Instances | base, on | **stage, on** | base, off | stage, off (a control) | stage, off, with the proxy `Ahead` |
|---|---|---|---|---|---|
| the packages' own, at types known when precompiled | 9 | 9 | 9 | 9 | 3 |
| Base's, at the packages' types | 15 | 14 | 15 | 14 | 1 |
| **the count** | **24** | **23** | **24** | **23** | **4** |
| the packages' own, at types made in the session | 7 | 6 | 7 | 6 | 6 |
| Base's, at types made in the session | 40 | 40 | 40 | 40 | 40 |
| Base's, else | 87 | 89 | 87 | 87 | 100 |
| TraitWorld, other packages, the user's | 22 | 25 | 22 | 22 | 22 |
| all | 180 | 184 | 180 | 179 | 176 |

- **The comparison that counts is "base, on" against "stage, on": 24 → 23, no gain.** The criterion asks for a quarter fewer; less than a tenth fewer is no gain.
- **The one fewer is `isempty(::Vector{Column})`.** It falls in the control as well, where nothing is checked. So it comes from the library's repair, not from typing.
- Before 908 was repaired the stage had 29 with the engine on, 9 own and 20 of Base's. The proxy `px` had 27, 9 and 18 (`logs/first/`).

**Why it does not fall.** The check gives a verdict. It compiles nothing. What a package's image holds is what the package's workload ran. That did not change, so the session compiles the same.

**The 24 of the base, by cause** (the stage lacks one of the last 15):
- 3 are entries of checked modules at types the workload never ran: `celltypetext` at `Vector{String}` and at `Vector{Int64}`, `nrows` at `Vector{String}`. The check knew that these signatures are possible, and nothing used that.
- 6 are of the packages' ordinary layer: `TraitCSV.read(::String)`, the `show` of a table and of a schema, `schema(::Table{Any})`, `_valueless`, `_define_schema`. No check covers them.
- 15 are Base's display code at the packages' types: the prompt's own closures for each type of result, `show` of a `Vector{ColSummary}`, its alignment.
- TraitMakie has none. Its workload covers what the session does.

**What does lower it.** The proxy `probes/Ahead` is a package that precompiles these 24 signatures. The count falls to 4. The first look goes from 173 to 81 ms, the printed schema from 135 to 1 ms, `describe` from 193 to 3 ms (`logs/times.txt`). The trimmed binary grows by 2 %. The proxy's list was read from this session's trace, so it shows the most there is to gain here, not what a rule would find. What a rule could do: finding 909.

## Times, engine off

Medians of 5 sessions by turns (`logs/times.txt`):

| | base | stage | |
|---|---|---|---|
| the session without its builds | 6126 ms | 5315 ms | −13 % |
| load, to the first look | 180 ms | 173 ms | −4 % |
| save the histogram | 113 ms | 105 ms | −7 % |
| the quick build | 9735 ms | 9203 ms | −5 % |
| the trimmed build | 44756 ms | 44506 ms | −1 % |
| the trimmed binary's size | 10439 kB | 10463 kB | +0.2 % |
| the trimmed binary's run | 100.8 ms | 101.5 ms | +0.7 % |

The −13 % is no gain to claim. Most of it is `using`, and the next table shows the load unchanged. Without `using` the session takes 3636 and 3450 ms (`logs/times-px.txt`).

Alone in fresh processes (`logs/cost-off.log`; 4 precompilations, 15 loads):

| | base | stage | |
|---|---|---|---|
| precompile TraitTables, TraitCSV, TraitMakie | 5.1, 12.2, 19.2 s | 5.1, 11.0, 19.5 s | +0.9, −9.8, +1.3 % |
| load the three | 463 ms | 466 ms | +0.6 % |
| the first table shown | 84.4 ms | 85.6 ms | +1.4 % |
| the first histogram saved | 54.3 ms | 55.0 ms | +1.2 % |
| images | 3304, 1261, 5132 kB | 3450, 1252, 5324 kB | +4.4, −0.7, +3.7 % |

The quick binary's first run inside the session ranges from 0.55 to 2.0 s in every arm. Its medians (1034, 1392) say nothing. Run alone it takes 361 and 362 ms.

## Times, engine on

The session's steps are in the criteria of the second part, above. Without its builds it takes 6895 ms at the base and 7122 ms on the stage. Most of that difference is `using`, which varies from run to run (finding 915).

Alone in fresh processes, on the final build (`logs/cost-on.log`; 4 precompilations, 15 loads):

| | base | stage | |
|---|---|---|---|
| precompile TraitTables | 5.2 s | 10.9 s | +111 % |
| precompile TraitCSV | 12.3 s | 17.8 s | +44 % |
| precompile TraitMakie | 23.8 s | 28.2 s | +19 % |
| load the three | 549 ms | 581 ms | +5.8 % |
| the first table shown | 73.2 ms | 72.7 ms | −0.7 % |
| the first histogram saved | 54.7 ms | 53.1 ms | −2.9 % |
| images | 3242, 1263, 5061 kB | 10527, 1431, 17385 kB | +225, +13, +244 % |

**Before 908** the mode cost a session much: the first look 175 → 1352 ms, the first save 113 → 1101 ms, the trimmed binary +16 % (`logs/times-px.txt`, `logs/first/`). The arm `px` there is the first part's proxy, `probes/mode-ends.patch`. It did not run by turns with the other arms, and its quick builds ran on a cold cache, so its times are no result.

Sets of sessions that are kept: `logs/first/` (the first part), `logs/second/` (908 without the two repairs that followed), `logs/cold/` (the prepared image missing), `logs/before-unlink/` (TraitWorld f3c2121), `logs/session/` (final).

## Where `using` goes (finding 915)

One trace and a few repeats at the base (`using.sh`, `logs/using-base-off.log`):
- `using` of the three packages takes 1.7 to 3.6 s on the clock. It uses about 0.98 s of CPU, and 0.14 s of that is compilation.
- The packages' own load lines add up to about 0.8 s. The largest are TraitWorld with 179 ms and ODECore with 83 ms.
- The rest is waiting. With the 76 MB of images read just before, it takes 1.97, 1.21 and 1.05 s. So most of the waiting is for the shared file system.
- Nothing was changed for it.

## Stability

`logs/late-off.log`, `logs/late-on.log`: InlineStrings, OffsetArrays, a package with a new cell type and column (`probes/LateCell`) and one with a new plot type (`probes/LatePlot`), in 10 orders.
- The packages' own instances that end: 0 in every order, both engines, base and stage. The program run again compiles 0 and prints the same.
- **So this shows no gain from typing.** The trait modules were stable before. The engine-on run is on the final build.
- One of the packages' own instances is dead right after loading, at the base and on the stage alike.
- What the stage adds: LatePlot in strict mode passes the check only on the stage's packages. On the base's TraitMakie 3 of its 4 methods have an obligation that no check discharged.

## No regression

- The ports' tests: all pass, engine off and on (`logs/ports-*.log`).
- The pictures of the session and of both binaries: one md5 each over all sessions of all arms (`logs/*/*.md5`).
- The oracles of the first part, on TraitWorld 745b1ad (`../oracle-runs/whole/`, `*.counts`; the second part's are above):
  - gates 279 pass, 2 known failures (n75, n130); library 28 of 29, `declsigs.jl` known;
  - corpus 366 of 484, the rest expected; Base's suites, the scan and the record: the known rows only;
  - the four trimmed programs, run again on the final ports: 0 errors, output and pictures equal.
- The suites of the ecosystem's packages: TraitDifferentialEquations and the forks pass; NetworkDynamics has its known failures.
- The five packages of stage comp: the 118 lines of verdicts and builds are equal to stage decl's (`logs/comp/run.out`; again in the second part, `logs/comp2/run.out`).
- Gates n294 to n297 are new. Each passes on the stage and fails on the base (`logs/gate-n29*-{stage,base}.log`).

## Finding 910: a result whose type is computed (756's design, on paper)

`select(t, :group, :conc)` returns a table whose schema is computed from `t`'s. Not built in this stage.

**The rule.** A declared result may call a `:foldable` function of the method's type variables, of constants, and of value arguments that are never assigned again:

```julia
function select(t::Table{S}, names::Symbol...)::Table{selected(S, names)} where {S}
```

This is legal Julia today: the expression is evaluated at entry, and the value is converted at the return.
- **The check, at an open `S`:** the expression is a fresh stand-in, with the function and its arguments as written for its key. The same expression in the body has the same key. Another spelling is refused.
- **The caller:** at a known `S` and constant names the function is evaluated, and the result is a concrete type. At an open `S` the result is a `Table{X}` with `X` unknown.

**How Mojo does it** (read at the source):
- A result's type may compute with parameters: `-> SIMD[dtype, ls_size + rh_size]`. The value of a `comptime` expression can be a type, but "a function can't return a type as a value" ([parameters](https://mojolang.org/docs/manual/parameters)).
- "Mojo cannot always figure out whether some parameterized types are equal". The author then writes `rebind`, which is checked where the types are known: "If the types don't match, compilation fails" ([rebind](https://mojolang.org/docs/std/builtin/rebind/rebind/)).
- Functions run at compile time as a separate small program. One that raises or does I/O does not ([compile-time evaluation](https://mojolang.org/docs/manual/metaprogramming/comptime-evaluation/)).
- So Mojo compares expressions as written, and has a checked way out for two spellings. The rule above has the first. The second is `convert` at the return, which Julia has.

**What could show the rule wrong:** the function raises, or returns no type, at some `S`; it does not answer the same in every world; two spellings of one type are common in real code.

**Why it is a mechanism of its own, and not a small step:**
- the key needs the identity of value arguments, which the check does not track;
- `selected` reflects on `S`, so nothing can check it at an open `S`: each such function is one assumption, and the design must say who vouches for it;
- Julia's inference reads a declared entry's result as a type, so the compiler must change.

## Findings

Repaired here:
- **902** (a rule choice) A module's strict mode did not say whose check it means. With the engine off the older check ran, which knows neither `@assume` nor what Base declares, and it refused right code. `@trait_module check = bounds` names the bounds check. With the engine off such a module is an ordinary trait module. Gate n294.
- **903** (a rule choice) `Table{Any}`, a table whose schema is not stated, was no declared type. A struct's parameter that no field mentions may be `Any`: no value read from it has an unknown type. Gate n295.
- **904** While an image is written, `string(typeof(x))` in a checked module was refused, although a build replaces the call in question. The refusal could stop the package's own precompilation. It is skipped there now, below a method that takes an `IO` only. Gate n296.
- **906** (was a tension) Engine on, `describe` of a table with a `Vector{Any}` column raised `NotFullyTypedError`, though the package's check had passed. Repaired with 908.
- **908** (a rule choice, decided by the main session) Engine on, the closed check ran again at the first run of entries that had passed. A check that passed ends the run-time mode of its module's code. What is lost is named above. Gates n294, n261.
- **907** A dependency checked in a session where its dependents are loaded, all in one world: the dependents' kept verdicts were asked without it, and "not yet" was kept for that world. Repaired in stage `keep`; the case holds on the merged heads.
- **914** Engine on, 6 of the packages' own instances were dead right after loading, more than at the base. On the final build there is one, as at the base (`logs/late-on.log`).

Open:
- **905** A method for `Column{Union{Missing,T}} where T` is "not yet" at an open column. So are the generator forms of `takepresent`; the direct loop, a barrier and a type argument are refused.
- **909** Being fully typed compiles nothing ahead. Proposal: where a module's check passes while its image is written, compile each entry at its concrete declared signatures and at the declared members it knows. This finds the 3 of the checked modules. The 6 of the ordinary layer need that layer to be typed. The 15 of Base's display need a rule for "a value of this type is shown at the prompt".
- **910** A result whose type is computed. Above. `select` and `dropmissing` stay out until then.
- **911** A package's own call at an argument typed `Type` is refused or "not yet"; so a recursion over types cannot be written.
- **912** An untyped `@nospecialize` helper passes the check, though the run-time mode refused it. Since 908 it is settled with its module, so by the rule it runs in a session (not tested); the check and the mode still disagree about it (`probes/typetext.jl` found it).
- **913** `save` to a directory that does not exist returns the path and says nothing: Cairo's status is dropped. The base too (`logs/unwritable-*.log`).
- **980, 981** Two of `next`: a session at a prompt leaves nothing for the next check; the display of a vector of structs compiles longer. In "On the merged heads".
- **915** `using` of the three packages waits for the shared file system for about half of its time or more. Above. Nothing changed.

**Rule choices that change what users see:** 902, 903 and 908. For users of TraitTables: `TableCore.select` and `TableCore.dropmissing` are gone; `select` and `dropmissing` of TraitTables are as before.

## How to run

All through `tools-local/onnode.sh`. `STAGE=base|stage|px` and `ENGINE=off|on` choose the arm (`common.sh`).
- `j.sh check.jl`: the verdicts. `gate.sh`: a gate. `ports.sh <package…>`: the ports' tests.
- `sessions.sh 5 base stage ahead`, then `times.py`: the sessions' times. `TRACE=1 session.sh 1`: the count.
- `who.sh`: what asks at run time, with a backtrace. `image.sh`: the images, part by part. `using.sh`: where `using` goes.
- `kept.sh`: verdicts with kept code against none. `first.sh`: the first check and quick binary, `next` and the stage. `left.sh`, `describe.sh`: findings 980 and 981. `STAGE=next` is the arm of `keep`'s trees; `STORE=1` turns the store across sessions on; `SET=<name>` names a set of sessions.
- `cost.sh`: precompilation, load, the first table and histogram. `late.sh`: the later packages.
- `probes/`: the single questions, each with its log. `px` is the first part's proxy: the library with `probes/mode-ends.patch`, on the base's julia.
