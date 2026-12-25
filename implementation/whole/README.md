# whole: the session's packages through the check, whole (E-986)

Three trait modules lie between a CSV file and a picture: TraitTables' `TableCore`, TraitCSV's `CSVCore`, TraitMakie's `PlotCore`. This stage brings each through the package check whole, in `@enforce_fully_typed`, and measures what a user has of it. The plan: `writeup/plans/2026-12-24-one-session.md`, order 5.

**Base:** julia 42bb66d562 (`wt/decl-julia`, not changed here), TraitWorld b3ca75e, TraitTables 7b849fd, TraitCSV 266e15d, TraitMakie a133867, TraitDifferentialEquations 3618806. At the base 133 of the 152 entries of the three modules pass (`../decl/logs/path-c2-decl-tw.log`): TableCore 22 of 26, CSVCore 16 of 18, PlotCore 95 of 108.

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

**The four modules pass whole, on 24 assumptions, and the speed with the engine off stays. The count that matters most does not fall: 24 instances at the base, 24 on the stage. Being fully typed does not by itself save a user any compilation.** With the engine on, the strict mode costs much time in a session and stops one ordinary table.

Heads: julia 42bb66d562, TraitWorld 745b1ad, TraitTables bc40994, TraitCSV 05013ee, TraitMakie 0c9cc30, TraitDifferentialEquations 3618806 (unchanged), all on the branch `whole`. The branches of TraitTables and TraitMakie have one commit more, which changes only their README.

## The criteria

| Criterion | Verdict | What |
|---|---|---|
| 1. Whole | **Missed by two entries** | TableCore 26 of 26, CSVCore 18 of 18, PlotCore 108 of 108, the new Backend 24 of 24 (`logs/check-stage-on.log`). `select` and `dropmissing` left the checked module (finding 910); they had not passed at the base. Engine off: tests, session and output as the base. |
| 2. Assumptions | Met | 24, in one module, each run by a test, each `holds` (`logs/ports-TraitMakie-stage-{off,on}.log`). |
| 3. The count | **No gain** | 24 → 24 with the engine off, 24 → 29 with it on. Below. |
| 3. Times, engine off | Met, with one exception to read with care | Below. The quick binary's first run inside the session is 1034 → 1392 ms; it has no limit of its own above. The first check was not timed alone: it is part of the quick build. |
| 4. Stability | Met | 0 of the packages' own instances end, in 10 orders, engine off and on. The base: 0 too. |
| 5. No regression | Engine off met; **engine on missed** | Engine on, one testset of TraitTables stops at a `Vector{Any}` column (finding 906). The base passes it. The trimmed programs and the pictures are equal. |
| 6. Ordinary code | Met | API unchanged; 5 lines outside the assumptions' module are there only for the check. Below. |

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

The target session, before its builds (`logs/session/<arm>-compiled.tsv`, `probes/classify.jl`; one traced session per arm):

| Instances | base, off | stage, off | stage, off, with the proxy | base, on | stage, on |
|---|---|---|---|---|---|
| the packages' own, at types known when precompiled | 9 | 9 | 3 | 9 | 9 |
| Base's, at the packages' types | 15 | 15 | 1 | 15 | 20 |
| **the count** | **24** | **24** | **4** | **24** | **29** |
| the packages' own, at types made in the session | 7 | 6 | 6 | 7 | 6 |
| Base's, at types made in the session | 40 | 40 | 40 | 40 | 40 |
| Base's, else | 87 | 87 | 100 | 87 | 141 |
| TraitWorld, other packages, the user's | 22 | 22 | 22 | 22 | 36 |
| all | 180 | 179 | 176 | 180 | 252 |

**Why it does not fall.** The check gives a verdict. It compiles nothing. What a package's image holds is what the package's workload ran. That did not change, so the session compiles the same.

**The 24, by cause:**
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

Here the modules' strict mode is in force. It costs a lot (`logs/times.txt`, `logs/cost-on.log`):

Medians of 5 sessions (`logs/times-px.txt`). The last column is a proxy, read below:

| | base | stage | the mode ends once the check passed |
|---|---|---|---|
| the session without its builds | 5841 ms | 9334 ms | 5555 ms |
| the same, without `using` | 3400 ms | 6895 ms | 4566 ms |
| load, to the first look | 175 ms | 1352 ms | 180 ms |
| describe | 182 ms | 702 ms | 196 ms |
| save the histogram | 113 ms | 1101 ms | 873 ms |
| data and solution, drawn | 141 ms | 355 ms | 246 ms |
| the quick build | 8.9 s | 7.0 s | 17.1 s |
| the trimmed build | 40.8 s | 61.2 s | 43.8 s |
| the trimmed binary's size | 10460 kB | 12119 kB | 11246 kB |
| the trimmed binary's run | 93 ms | 102 ms | 102 ms |
| the quick binary's run | 354 ms | 2878 ms | 2151 ms |

Alone in fresh processes:

| | base | stage |
|---|---|---|
| precompile TraitTables, TraitCSV, TraitMakie | 5.2, 12.7, 23.8 s | 15.3, 21.2, 36.0 s |
| load the three | 538 ms | 579 ms |
| the first table shown | 71 ms | 1201 ms |
| the first histogram saved | 52 ms | 1472 ms |
| images | 3242, 1265, 5056 kB | 10598, 2898, 18482 kB |

**Why.** The mode has a second check, at run time. The compiled code of a strict module calls it where a call is left to a session. It then runs the whole closed check for that instance, at its first run, although the package's check has passed the entry. The base has no strict mode in these modules, so it pays nothing. Findings 906 and 908.

**The proxy** (`probes/mode-ends.patch`, the arm `px`): where a module's check passes while its image is written, the module's run-time mode ends in that image. The three modules still pass (`logs/check-px-on.log`), and a `Vector{Any}` column is described as at the base (`logs/typetext-px-on.log`).
- It removes the cost of the first look and of `describe`.
- **It does not remove all.** The first save, the quick binary's run and the fits stay slow, and the quick build takes twice the base's time. The trace of one session still shows the closed check at the first save (`logs/session/px-on-compiled.tsv`). What calls it there was not found.
- Its five sessions ran after the other two arms, not by turns with them, on a machine that was then up to 14 % slower for steps that no arm changes ("solve again"). Differences below that say nothing.
- It does not model a module that is changed after its image is written, nor other code that reads the mode.

## Stability

`logs/late-off.log`, `logs/late-on.log`: InlineStrings, OffsetArrays, a package with a new cell type and column (`probes/LateCell`) and one with a new plot type (`probes/LatePlot`), in 10 orders.
- The packages' own instances that end: 0 in every order, both engines, base and stage. The program run again compiles 0 and prints the same.
- So typing shows no difference in stability here. The trait modules were stable before.
- What the stage adds: LatePlot in strict mode passes the check only on the stage's packages. On the base's TraitMakie 3 of its 4 methods have an obligation that no check discharged.

## No regression

- The ports' tests: engine off, all pass; engine on, TraitCSV and TraitMakie pass, TraitTables stops in "missing cells" (`logs/ports-*.log`; the base passes it, `logs/ports-TraitTables-base-on.log`).
- The pictures of the session and of both binaries: one md5 each over the 25 timed sessions of `base`, `stage` and the proxy `ahead` (`logs/session/*.md5`).
- The oracles on TraitWorld 745b1ad (`../oracle-runs/whole/`, `*.counts`):
  - gates 279 pass, 2 known failures (n75, n130); library 28 of 29, `declsigs.jl` known;
  - corpus 366 of 484, the rest expected; Base's suites, the scan and the record: the known rows only;
  - the four trimmed programs, run again on the final ports: 0 errors, output and pictures equal.
- The suites of the ecosystem's packages: TraitDifferentialEquations and the forks pass; NetworkDynamics has its known failures.
- The five packages of stage comp: the 118 lines of verdicts and builds are equal to stage decl's (`logs/comp/run.out`).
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

Open:
- **905** A method for `Column{Union{Missing,T}} where T` is "not yet" at an open column. So are the generator forms of `takepresent`; the direct loop, a barrier and a type argument are refused.
- **906** (a tension) Engine on: `describe` of a table with a `Vector{Any}` column raises `NotFullyTypedError`. The design says so: `Vector{Any}` is no declared type, and the program answers for it (traits §14, rule 18). But the user wrote ordinary code, the package's check passed, and with the engine off it works. Proposal: with 908.
- **907** A dependency checked in a session where its dependents are loaded, all in one world: the dependents' kept verdicts are asked again without it, and "not yet" is kept for that world. Proposal: `take_kept!` stops at the package it began with.
- **908** Engine on: the closed check runs at the first run of entries that already passed. Costs above. Proposal, for 906 too: when a package's check passes, its modules' run-time mode ends in the image. What is lost: an error in a session at an undeclared type. A build still refuses that.
- **909** Being fully typed compiles nothing ahead. Proposal: where a module's check passes while its image is written, compile each entry at its concrete declared signatures and at the declared members it knows. This finds the 3 of the checked modules. The 6 of the ordinary layer need that layer to be typed. The 15 of Base's display need a rule for "a value of this type is shown at the prompt".
- **910** A result whose type is computed. Above. `select` and `dropmissing` stay out until then.
- **911** A package's own call at an argument typed `Type` is refused or "not yet"; so a recursion over types cannot be written.
- **912** An untyped `@nospecialize` helper passes the check, and raises at its run with the engine on. The check and the run-time mode disagree about it (`probes/typetext.jl` found it).
- **913** `save` to a directory that does not exist returns the path and says nothing: Cairo's status is dropped. The base too (`logs/unwritable-*.log`).
- **914** Engine on: 6 more own instances (`summarize` at compiled columns) are dead right after loading; for each, another one holds (`logs/dead-stage-on.log`).

**Rule choices that change what users see:** 902 and 903. For users of TraitTables: `TableCore.select` and `TableCore.dropmissing` are gone; `select` and `dropmissing` of TraitTables are as before.

## How to run

All through `tools-local/onnode.sh`. `STAGE=base|stage|px` and `ENGINE=off|on` choose the arm (`common.sh`).
- `j.sh check.jl`: the verdicts. `gate.sh`: a gate. `ports.sh <package…>`: the ports' tests.
- `sessions.sh 5 base stage ahead`, then `times.py`: the sessions' times. `TRACE=1 session.sh 1`: the count.
- `cost.sh`: precompilation, load, the first table and histogram. `late.sh`: the later packages.
- `probes/`: the single questions, each with its log. `px` is the stage with `probes/mode-ends.patch` on the library.
