# join (E-994): stages whole and ode on `next`, and findings 980 and 981

Two finished stages (`../whole`, `../ode`) come onto one build that already holds `rec`, `ends`, `keep` and `drops`. Two faults are repaired (980, 981). Every check runs on the merged heads.

**Base** ("`next`"): julia c6ebde54d0 (`wt/drops-julia`), TraitWorld 5df2936 (`wt/keep-tw`), TraitTables 7b849fd, TraitCSV 266e15d, TraitMakie a133867, TraitDifferentialEquations 3618806. **Stage** ("join"): the branches `join` of the same repositories: julia 569d9b62df, TraitWorld 4e093c2, TraitTables 658c5e6, TraitCSV 05013ee, TraitMakie 6f0beae, TraitDifferentialEquations 51f65f7, TraitReport ec34d12. The oracles ran with the experiments at 694cbb27; later commits change logs, scripts of this directory, `known.txt` and the text of two mutants.

**The merge holds: no verdict is lost, the oracles fail only where known, both faults are repaired. One bound is missed: the first check of a new session is 5.4 % slower than `next`, 3 % was allowed. Two thirds of it come from `ode`'s port.**

# What decides, written before the first run on the merged build

*Nothing in this section is changed after the first run.*

"Engine on" is the bounds check compiled in (the library's preference `bounds_engine`). "Engine off" is what a user has by default. "By turns" is stage and `next` in alternation, medians, each with stores filled alike.

1. **No verdict is lost.** Engine on:
   - TableCore 26 of 26, CSVCore 18 of 18, PlotCore 108 of 108, Backend 24 of 24;
   - ODECore 170 of 173 as `ode` left it, 172 with TraitArrayTools' mode line; TraitArrayTools 12 of 12 with it;
   - comp's packages as `../rec/logs/comp`, but TextTables, which `ode` changed from 46 of 52 to 47 of 49;
   - a verdict that rests on kept code equals the verdict from nothing: 0 differ, between processes, with an edit between the sessions too.
2. **The oracles** fail only where `tools/oracles/known.txt` says so. A failing item that `drops`, `whole3` and `ode` do not have is explained.
3. **Tests.** The four ports' own tests pass, engine on and off.
4. **Times, against `next` by turns.** Not slower than 3 %:
   - the target session, engine off, store on (all inputs without the builds, and the whole);
   - the first check of the target program in a new session.
   - The quick build at a prompt, with a store that a prompt session filled: at `next` it finds nothing (7.1 to 7.7 s in `whole`); wanted: what it takes after a script has filled the store (4.2 s there).
   - ODECore's first solve: at most 25 ms (`drops` measured 21.7 ms with the branches `ode`).
5. **980:** after a prompt session one image of checks is left and the next prompt session loads it. Gate n318 fails on `next` and passes here.
6. **981:** the stage and the cause are named by a measurement. Where a repair is made: `describe`'s first display compiles in at most 170 ms (154 before the three stages), and nothing that must end holds (gate n319, stage `ends`' and `drops`' tests of stale answers).
7. A time or a verdict that differs is explained, not only noted.

# What holds

Node load is in each log's header. "By turns" is as above. Engine off unless said.

| What | Wanted | Result | Log |
|---|---|---|---|
| Verdicts, engine on: TableCore, CSVCore, PlotCore, Backend | 26, 18, 108, 24, all | 26/26, 18/18, 108/108, 24/24 | `logs/path-modes.log` |
| TraitArrayTools, with an enforcing mode line | all | 13/13. `ode` counted 12; the constructor is one entry more | `logs/path-modes.log`, gate n297 |
| ODECore | 172 of 173 | 172/173; left: `getindex(::ParamView, …)` | the same |
| TraitIndexing | no bound | 10 of 16: 1 refused, 5 not yet | `logs/path-modes.log` |
| comp's packages, engine on | as `rec` and `ode` | equal to `ode`'s: Uncertain 81/81, RingBuffers 23/23, SortedMaps 31/33, Numerics 61/61, TextTables 47/49, Lab 35/36 | `logs/comp/` |
| Verdicts with kept code against none, engine on and off, two processes, four kinds of edit between | 0 differ | 0 differ of 797 questions (on) and 363 (off), in each of the four | `logs/kept-join-on.log`, `-off.log` |
| Oracles | only known failures | corpus 366/484; gates 303 pass, n75 and n130 known; lib 28/29; suites, base, scan, record known; mbuilds 4 programs, 0 errors; sagc 0 findings | `../oracle-runs/join/` |
| Mutants of the check | as before | 14 of 15 caught; `ctor-unasked` is not, as before (`../chk4/README.md`) | `logs/mutants-join.log`, `-effect.log` |
| The ports' tests, engine on and off | pass | pass, all four | `logs/ports-*.log` |
| The target session without its builds, 5 by turns, both stores filled by a script | at most +3 % | 4872 → 4968 ms, **+2.0 %** | `logs/times-script.txt` |
| The same, both stores filled at a prompt | no slower | 5456 → 4288 ms, −21 % | `logs/times-prompt.txt` |
| The quick build at a prompt, store filled at a prompt | about 4.2 s | 6773 → 3866 ms, −43 % | `logs/times-prompt.txt` |
| The quick build, store filled by a script | at most +3 % | 3651 → 3744 ms, +2.5 % | `logs/times-script.txt` |
| **The first check of a new session, 8 by turns** | at most +3 % | 1950 → 2055 ms, **+5.4 %: missed** | `logs/first-off.log` |
| ODECore's first solve, 9 by turns | at most 25 ms | 21.7 → 21.5 ms | `logs/solve.log` |
| 980 | gate n318 | fails on `next`, passes here | `logs/gates-new-*.log` |
| 981: `describe`'s first display, what it compiles | at most 170 ms | 377 → 151 ms; before stage `keep` 152 | `logs/describe.log`, gate n319 |

# What differs from `next`, and why

- **The first check, +5.4 %.** Taken apart in `logs/parts.log` (8 by turns, another set, medians):

  | Build | First check | |
  |---|---|---|
  | `next` | 2072 ms | |
  | + julia of join | 2092 ms | +20 |
  | + the library, the tables, CSV and plot packages | 2122 ms | +30 |
  | + the ODE port with its typed core | 2214 ms | **+92** |

  - In this set the whole is +142 ms (+6.9 %).
  - The port's part is code that the check infers anew in each session, because it rests on the program. The first round takes 820 ms before the port's change and 924 ms after it. It infers 69 pieces more (`logs/check-parts.log`, 3 runs).
  - **The cause:** `ode` made the jacobian's form a type parameter of `CoreProblem`. The core's functions (`advance!`, `core_rhs!`, `core_solution`, `core_problem`) are now inferred for each pair of forms: 5 pairs, where there were 3 forms (`logs/own-names.log`). Finding 1004. Not repaired here: it is a choice of the port's architecture, not a fault of the merge.
- **The trimmed binary of the target program** takes 38.4 → 41.2 s to build and is 2.4 % larger, about 240 kB. Of the four programs of the oracle `mbuilds` only `ode` grew (6,562,584 → 6,760,776 bytes); the table, the report and the plot are equal. So it is the ODE port too. That the pairs of forms are the cause here as well is likely and not checked.
- **Loading is 20 to 110 ms dearer.** With warm files 744 → 762 ms at a prompt and 694 → 752 ms in a script (`logs/using.log`, 5 runs). With the files dropped from the cache 1496 → 1605 ms (`logs/using-cold.log`, 12 runs, runs from 1322 to 2068 ms). `ode`'s README has the same, from an extension, methods and memberships. In the sets of sessions `1 using` goes up in one and down in the other. An arm that runs twice in a row reads warm files there.
- **"solve", "describe" and the display are faster in the set `prompt`** (solve 151 → 107 ms). The store across sessions now keeps code from a prompt too: 23 statements that name REPL, 0 on `next`.
- **The oracle `record` had 16 rows it did not know,** all at finding 969's site. The same 16 come from `ode`'s library and port on `next`'s julia (`logs/record-969.log`). `drops` lets the check reach that frame, `ode`'s typed core reaches it at more types. No verdict reads this record. `tools/oracles/known.txt` now knows the row's second text.
- **comp: nothing of verdicts, tests, builds or outputs differs** from `ode`'s and `whole`'s runs.
  - One warning about `f6(::Int64)` is gone, by `whole`.
  - A later load of FillArrays ends 176 pieces of Julia's code, not 149. The 27 more are code that prints matrices. Before 981's repair it was already dead by then, so more is left to end. The packages' own code that ends is the same: 0.
  - What builds ahead: the same counts for the six packages and two programs as `ode`'s. The lists print some entries in another order.
  - `builds_ahead` for the six packages and two programs takes 20 minutes, on every build tried (`logs/ahead-*.log`). Finding 1005.

# Finding 980: a prompt leaves nothing for the next session

- **The cause.** At a prompt, Julia loads the packages of its REPL for itself. They are in the complete list of loaded packages, not in the table in which a name is looked up. `Dates` is one of them. TraitTables uses `Dates`. The function that lists a session's packages asked the table alone, found no name for `Dates`, and gave up the whole list without a word.
- **The rule.** A package that Julia loaded for itself is a loaded package. The complete list is asked, where a list is written, where an image is named, and where one is loaded. This holds for the store across sessions and for the checks' store.
- **What has no name in another process** (a package without an image) is left out of the checks' list. It no longer costs the rest.
- **The commits:** julia 4f091e4778 (`base/sessionstore.jl`), TraitWorld 4e093c2 (`src/kept_store.jl`).
- **The gate:** `../gates/n318_a_prompt_leaves_its_checks.jl`. A real prompt session, a second one that takes what the first left, a script, and a process that keeps nothing. The first makes 715 pieces of code, the second 2.

# Finding 981: the display compiled again

- **The stage is `keep`, its library.** `describe`'s display compiles 152 ms on `ends`, 376 on `keep`, 377 on `drops` (`logs/describe.log`, 5 runs).
- **The cause is finding 990.** The library lays its own `show` methods over Julia's, for builds alone. Julia's own code never sees them. Still, their arrival ended code of Julia's that rested on "no method covers all of this call", among it the function that prints a vector. The first display compiled it again.
- **The repair,** a few lines at the rule (julia 569d9b62df, `src/gf.c`): a method of another table than Julia's ends no code of Julia's own. Code compiled for the other table still ends.
- **The gate:** `../gates/n319_a_table_laid_over.jl`; two of its rows fail on `next`.
- **Checked beside the oracles:** Julia's own tests `Compiler/AbstractInterpreter` and `special_loading` pass. `Compiler/invalidation` fails in three places, on `next` too (finding 984).

# Findings

- **980** Repaired, as above.
- **981, 990** One fault, repaired in our julia, as above. Plain v1.13.2 has 990 too.
- **969** 16 more rows of the record at the same site; no verdict reads them (`logs/record-969.log`).
- **982** At a prompt the library reads an empty list of dependencies for a package that uses `Dates`, or another package the REPL loads: `_read_package_deps` (`ownership.jl`) asks the table that 980 is about. Other readers: `composing.jl:58`, `session.jl:389`, `quick.jl:54` and `:243`. On `next` too. Proposal: 980's rule there. `logs/deps.log`
- **983** A type with `All{…}` inside is printed as bare `All` in a list of kept code, and the process that writes the image does not know that name. Such code is not kept: 14 of 1,829 pieces here, 16 of 1,283 on `next`. A loss of kept code only. `logs/writer.log`
- **984** Three tests of Julia's `Compiler/invalidation.jl` (lines 108, 211, 273) compare with `Effects()`, whose default has our added bit `nodyncall` set. The tests need adapting; v1.13.2 passes them. `logs/overlay-tests-*.log`
- **1003** The report's note "settled at a pirate's method" is missing in a check from nothing for 25 of 55 signatures that have it from an image. The verdict is the same. On `next` too. `logs/pirate-note.log`
- **1004** A type parameter for each function that a typed core holds multiplies the core's code by the forms of each: `CoreProblem{T, F, J}` has 5 pairs. The first check of a session pays 92 ms for it, a build perhaps the 2.4 % of size. Proposal: one form for the jacobian inside the core, since its call is not in the inner loop of an explicit solver; measure Rodas5. `logs/own-names.log`, `logs/check-parts.log`
- **1005** `builds_ahead` of `Numerics` takes 340 to 370 s and `program_report` of comp's program 400 to 440 s, on four builds alike. Single questions about Julia's sorting take 5 s. A user who asks for this report waits minutes. `logs/ahead-*.log`
- **1006** `tools/closure_types/run.sh` starts by default in an environment without the entry for the port's new extension (`ftt2/env-odecore-ftt2`). It must be resolved again before its next use.

# Rule choices

1. **A package that Julia loaded for itself counts as loaded,** for both stores (980).
2. **A module without a name in another process is left out of the checks' list.** The rest is kept.
3. **A method of another table ends no code of Julia's own table** (981, 990).
4. **The mode lines:**

   | Module | Its line | Why |
   |---|---|---|
   | TraitArrayTools | `@enforce_fully_typed @trait_module check = bounds` | it passes whole |
   | ODECore | `@trait_module`, no mode | one entry of 173 does not pass, so it cannot enforce. The warning line was measured and is dear: a module is settled only when all of it passes, so all 173 entries stay in the run-time mode |
   | TraitIndexing | `@trait_module`, no mode | 10 of 16 pass |

   ODECore with the warning line (`logs/modes.log`, 3 rounds, engine on): precompilation 83 → 306 s, the first solve 24 ms → about 6 s, Lorenz 739 → 1027 µs.

# What was missed

- The first check: +5.4 %, 3 % allowed. Located, not repaired (1004).
- That the trimmed binary's growth has the same cause is not checked.
- One question of the kept verdicts (`ODECore.Newton`) was asked on one side only. The other side took that code from the store across sessions.
- Three jobs were void and were run again: two sets of sessions on a node with load 89, and a first run of `parts.sh` in a directory without the CSV files.

# What is left

- **For the merge:** `TraitDifferentialEquations/Manifest.toml` of the main tree (not in git) needs the entry for the new extension. The manifests in use here have it. Those of finished stages stay as they are.
- The binary of `wt/join-julia` names commit 4f091e4778 (finding 989): it was built before the commit of `gf.c`. The sources are equal to 569d9b62df.
- 1004, before ODECore is made to enforce.

# How to run

Each script's first lines say what it does and give its command, through `tools-local/onnode.sh`. `common.sh` names the arms (`STAGE`), the engine (`ENGINE`) and the store across sessions (`STORE=1`; `env.sh` turns it off).

- Verdicts: `path.sh`, `modes.sh`, `kept.sh`, `mutants.sh`; comp: `../comp/run.sh`, its last steps side by side `comp_rest.sh`.
- Times: `sessions.sh`, `first.sh`, `solve.sh`, `using.sh`, `using_cold.sh`; what a difference comes from: `parts.sh`, `parts_trace.sh`, `check_parts.sh`, `own_names.sh`, `ahead.sh`.
- 980 and 981: `left.sh`, `describe.sh`, `display.sh`, `overlay_tests.sh`, `gates.sh`; the ports' tests: `ports.sh`.
