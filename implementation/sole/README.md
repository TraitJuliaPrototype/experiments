# sole (E-1011): one check of fully typed packages

The bounds engine (`TraitWorld/src/bounds.jl`) is the only check of a fully typed package. It is compiled in, with no preference. The present check, its doors, its tests and its gates are gone. At types it knows, the check asks a call what a build asks of it. A pass says what it rests on.

**Base:** julia `next` b0e918e1c4 (unchanged: this stage has no commit in Julia), TraitWorld `turn` bf7c70a, merged meanwhile `unified` 26920e2 (`memr`, `late`). **Built:** TraitWorld `sole` f79bda2, TraitTables 181e6f4, TraitCSV 17e2bbf, TraitMakie 4afcfe0, TraitDifferentialEquations c6bc275.

"turn-off": the library before this stage with the present check, what a user had. "turn-on": the same with the engine by its preference.

# Results

| Condition | Result | Logs |
|---|---|---|
| `config` and `wide` are refused at their package | **Met.** `ConfigA` is refused: `isequal(::Bool, ::Any)` and `push!(::Vector{Int64}, ::Any)` do not build. `WideC` is refused: `holes(::Vector{Reading})` does not build. Before, both passed | `case-{config,wide}.log`, gate n373; before: `before-n373.log` |
| No verdict of the ports and comp lost | **Met.** The number of entries that pass, are not yet decided or are refused is as before, in all twelve modules. ODECore 1 not yet; SortedMaps 2, TextTables 2, Lab 1 | `states-turn.log`, `states-sole.log` |
| The three user packages pass after the reviewer's edits | **Met.** `heap`, `parser` and `fixed` pass and their programs build with 0 errors | `case-{heap,parser,fixed}.log` |
| A package's check at most 1.2 times slower | **Met for three of four, against turn-on.** TableCore 3.20 to 3.74 s (1.17), CSVCore 3.54 to 4.21 (1.19), ODECore 24.96 to 23.76 (0.95). **PlotCore 2.39 to 3.37 (1.41): not met.** It asks 209 calls of a build, at 5 ms each. Against turn-off each is faster: 22.0, 14.3, 19.5 and 129.8 s | `cost-after.log`, `states-sole.log` |
| A pass says what it rests on; `cond2`, `uniq`, `rank2` print it | **Met.** "fully typed, given 2 calls read from Julia's code" in the package's line, in `check_fully_typed(M)`, in `fully_typed(main)` and in the build's line. `UniqC` is refused as before | `case-{cond2,uniq,rank2}.log`, gate n376 |
| 1117: a declared result that names the method's variable, at a member | **Met** | gate n375; before: `before-n375.log` |
| 1090: n86 ends in six orders on two builds, and with stored answers hidden | **Met.** 48 to 77 s in all twelve runs. Before it did not end in 15 minutes. With a part of the images' answers hidden it ends each time; see finding 1125 for one row | `n86-order-{a,b}-{0..5}.log`, `n86-fix*.log`; before: `n86-a-0-0.log` |
| 1090: a gate of the recursion itself | **Met.** n377 | `after-n377.log`, `before-n377.log` |
| `turn`'s conditions | **Met.** The load ends none of the compiler's code (n351). An edit costs what it changed (n352) | `../oracle-runs/sole/gates.txt` |
| `engrev/override.sh`: at most 498 holes of 1,371 | **Met: 142 of 1,387**, with the run stopped before its end; in the groups both runs have whole 130 of 1,332, against 474 of 1,325. See "The holes" | `../engrev/logs/override-sole`, `samegroups.py` |
| The nine oracles, no new failure | **Met.** Gates 335 of 337: n130 and n75 are known. `lib` 29 of 29. Corpus 479 of 484: K40, N13, N14, Y6 and P1 are expected failures. `suites`, `base`, `scan` and `record` (417,188 calls read): known items only. `mbuilds` and `sagc` pass | `../oracle-runs/sole/summary.md` |
| Lines | Library `src/` 30,723 to 28,474: **2,249 fewer**. Julia: none changed | below |

## What a user pays

One node, by turns, both libraries on julia b0e918e1c4 (`cost-after.log`; `cost.sh`).

| | turn-off | turn-on | sole |
|---|---|---|---|
| `using TraitWorld`, median of 5 | 0.172 s | 0.245 | **0.242** |
| the library's image | 26.9 MB | 53.5 | **52.5** |
| first check of TableCore | 22.0 s | 3.2 | **3.7** |
| first check of ODECore | 129.8 s | 25.0 | **23.8** |
| the demonstration session: start | 0.345 s | 0.344 | **0.346** |
| the demonstration session: all inputs (second run) | 2.33 s | 2.45 | **2.42** |

**The load is 1.41 times the former default's.** The profile (`loadprof.log`, `perf` at 5 kHz):
- 0.07 s more. 0.055 s of it is Julia's test of the edges of the image's code at a load (`insert_backedges`: 63 to 118 ms).
- 0.021 s is the restore of a larger image (92 to 113 ms). The rest is as before.
- The engine is compiled code of the library, twice as many instances as without it. Each is tested at each load, used or not. Without that code in the image the first check costs its compile again. I kept it in: see finding 1128.

## The holes

`engrev/override.sh`: a passed package B adds a method, at its own type, to a function that a passed package A calls at an open type, with another result. A hole is a program that raises, gives a wrong value or does not build, where the typed caller C passes.
- **142 holes of 1,387 programs** (stage `turn`: 498 of 1,371). 132 raise a `MethodError` or a `TypeError`, 10 do not build. None is a wrong value without an error.
- What closed the others is part 1: the caller C names B's type, so its call of A is asked of a build, and refused where the build raises or dispatches. (515 programs that fail are refused at C; the reviewer's run had 158.)
- Where the rest are: 88 of the 142 replace `getproperty` (24), `memoryref` (21), `getindex` (18), `checkbounds` (15) or `isbitstype` (10) of Base at B's type.
- The run is not complete. I stopped it after half an hour with four of its 24 parts left. Three stood at the row where the reviewer's run ends too; the fourth was past it. Eleven ended by a crash of a program that replaces `getproperty` or a pointer's conversion, at the same rows as there. The groups both have whole are compared by `samegroups.py`.

## Lines, by file

| File of `src/` | before | after |
|---|---|---|
| `standin.jl` | 1,739 | 695 |
| `package.jl` | 1,294 | 341 |
| `recordshadow.jl` | 102 | 0 |
| `surface.jl` | 555 | 462 |
| `composing.jl` | 548 | 481 |
| `declared.jl` | 1,328 | 1,262 |
| `traitbase.jl` | 415 | 378 |
| `buildbase.jl` | 478 | 455 |
| `TraitWorld.jl` | 241 | 225 |
| `scope.jl` | 81 | 73 |
| `fullytyped.jl` | 1,928 | 1,924 |
| `implement.jl` | 1,232 | 1,230 |
| `bounds.jl` | 7,148 | 7,160 |
| `bounds_builds.jl` | 281 | 433 |
| `build.jl`, `causes.jl` | 1,051 | 1,053 |

# What was built

**1. One question at known types** (`bounds_builds.jl`; findings 1115, 1120).
- An entry that passes makes calls into other owners' code. `settle_builds!` asks each such call at known types the closed check from that call alone, with the build's replacements of Base. A no is the entry's fault.
- The question gives the same answer while an image is written as in a session. It needs the build's replacements there, which the library's image holds (`ask-*.log`).
- A call that no method takes is seen too. It is a fault where every run of the frame that makes it ends there, or where the frame is a checked package's.
- The calls of one check are asked in one state of the closed check, for they reach the same code of Julia's. With that, no record of the calls and no code compiled per type, TableCore's 95 calls take 2.0 s; they took 9.7 s (`askbench.log`).
- An entry whose own types are known is what a build compiles. Where a call alone does not build, the entry whole is asked, which knows more of the value.
- A store into a field by its name is asked as that field's conversion. The code of the store at its types has every field's.

**2. A pass says what it rests on** (1080). The calls whose types the check read from Julia's code, which declares nothing there, are counted. The count goes with the package to those that use it, and into the build's line.

**3. The switch and the deletion.** Gone: the preference `bounds_engine`, the option `check = bounds`, `check_method`, `builds_ahead`, `surface_calls`, `fully_typed(…; package = true)`, the present check's stand-in trace, and reader 5 of the record's shadow. `check_fully_typed(M)` returns the engine's report. Rule 19's net asks part 1's question at known types.

**4. A recursion meets itself** (1090). The stand-ins of a call's abstract places were named by the call, whose types hold the last ones. So each turn of a recursion had types of its own. They are named by the place and a level now: the least level that no stand-in of the call has. The call comes back to one it is in.

# Rule choices (mine)

- **A call no method takes** is a fault where it is certain and names a type that is not Julia's. At Julia's types alone finding 362 stands: the code raises as it does in a session. The exception is another checked package's code called at those very types.
- **Calls in Julia's own code, read at an open value, are not asked of a build.** They may stand on a branch that no type takes there. One whose every run raises at a type of the module's own stays a fault: `sort(v; by = x -> No(1))` with no `isless` for `No`.
- **An entry at known types that builds whole passes,** though one of its calls alone does not build.
- **At a box the second net asks a build first,** at the members there are. Where that says no, the entry is read at the box: an operation may have no member yet.
- **`check_signature` has one form,** the check's. Its argument `counts` is gone.
- **C-327.** While an image is written, a standard library loaded since is asked without the build's replacements for it.
- **T-285.** Row P1 of the corpus, a raise on purpose beside a narrowed branch, is refused falsely. The engine refused it before this stage too.

# What leaves with the present check

The main session retires these numbers in the references' tables and ledgers:
- **Deviations:** T-193 (X14), T-195 (Z9), T-203 (RS5), T-204 (Q20), T-205 (RV2, RV2B), T-206 (RV6), T-208 (E7A2, E7A3, E7A5 to E7A7, RX3, RX3B), T-215 (28 rows K, M44), T-246 (M12, M16, M17), T-247 (63 rows CB, CD, CE, CF, M40 to M42, Z6). In the record oracle: T-207, T-208, T-248.
- **Findings, as expected failures:** 450 (K41, K42), 484 (K43 to K49).
- **They stay:** K40 (455), N13 and N14 (T-200), Y6 (C-184). New: P1 (T-285).
- **Gate n96** is removed. The gates that ran twice, once with the preference, run once.

# Findings

- **1125.** The verdict of `hash(::Pkg.Resolve.Fixed, ::UInt)` depends on the answers an image holds. With most of them hidden from the compiler, n86 lists it as wider than declared: Julia's inference limits that recursion where no answer is stored (`n86-fixb-1-0.log`). Not repaired: it goes with the engine's reading of Julia's code.
- **1126.** Julia keeps parts that only the present check set: `ClosedCheck`'s `hook`, `unopt` and `modular`, and `declared_entries_trusted`'s reading of `__tw_check_passed__`. They can be deleted in a stage that touches the compiler.
- **1127.** With C-327: a package that calls such a library while its image is written may be refused for a call that builds. No case is known.
- **1128.** Loading the library costs 0.07 s more, most of it the test of the edges of code that the session may never run. A principled way: test the edges of an image's code at its first use, or keep the check's code in an image of its own that is loaded at the first check.
- **1129.** The record oracle did not read the corpus's codes with the engine on (since stage `turn`): Base raised while it printed a `NamedTuple` type that names a free variable. The oracle passes over such a name now, and reads 417,188 calls. Smaller programs with such a type print, here and on v1.13.2.
- **1130.** The record settles an `invoke` that the inliner leaves to dispatch, at `Base.padding` and `Base.CyclePadding` of a `Type{T} where T<:Integer` (class 308). Known lines added.
- **1131.** 142 of 1,387 programs of `engrev/override.sh` still pass at C and fail: B's method replaces one of Base's that A's code rests on. 132 raise, 10 do not build. It is the base for the next stage.

# How to run

- `common.sh`: the trees and the setting. `STAGE=turn` runs the base; `ENGINE=off` there is the present check.
- `cases.sh <case …>`: the reviewer's packages, a session and a trimmed program each. `states.sh <label>`: each entry of the ports and comp.
- `cost.sh <label>`, `loadprof.sh`: what a user pays, and where the load's time goes. `first.sh`: the first check of a module.
- `n86orders.sh`, `n86late.sh`, `nostore.jl`: n86 in orders, and with stored answers hidden.
- `ask.sh`, `askbench.sh`, `slow.jl`, `quick.jl`: the build's question and its cost. `one.sh <label> <gate …>`: single gates.
- `cases.jl`: the reviewer's packages, for the gates. `build_of.jl`: what a build says of one call, for the gates' programs.
