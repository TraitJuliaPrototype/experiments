# E-980, stage sc2: the schema made from the file in the session, and three places where a build or a verdict misleads

The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §1, §5b, §5c. It stands on [`sch`](../sch/README.md) (E-972), [`err`](../err/README.md) (E-973), [`quick2`](../quick2/README.md) (E-978) and [`bin`](../bin/README.md) (E-975). The user, 2026-12-24: "A minor idea: The session uses a helper that constructs the schema from the file it read interactively."

**Build:** julia `next` 38e69505a4 (`wt/err-julia`), not changed. The base: TraitWorld `unified` a36cf95, experiments `main` 87c68973, TraitTables 698cdcd, TraitCSV 46fa247. Branch `sc2` in each.

## 1. What decides, written before the first run

*Sharpened later where marked; not softened. A missed point is written down as missed.*

**The session as a whole**

| # | Point |
|---|---|
| S1 | The target session (`../sch/sessions/target.jl`) typed at a real prompt with `@schema Visit t` in place of the pasted struct builds the first time, quick and trimmed. Both print what the session printed, and both PNG files are byte-equal to the session's |
| S2 | A file that does not fit ends in the one line, exit 1, in both programs |
| S3 | The first check of the target program is not slower by more than 3 % than on the base (by turns, the median of at least 5) |

**1. `@schema` (758)**

| # | Point |
|---|---|
| A1 | `@schema Visit t` defines a struct equal, field by field, to the one `schema(t, :Visit)` prints, and shows it |
| A2 | A build after the sample file is deleted or changed gives the program of the session's struct. No process of the build opens the file (`strace`) |
| A3 | Used twice with another result: the session's struct is the later one, and so is the build's. A struct typed and one made by the macro in either order: the build has the one the session holds |
| A4 | Several tables: every one of the files can be read with the schema. A field stated beside the tables is as stated |
| A5 | Each of these ends in one readable message that names the case, and defines nothing: a name that is taken by something other than a struct of the session, a stated field that is no column, a column of missing cells only, an empty table, two columns of one name, a column without a name, no table |
| A6 | A column name that is no identifier works from the file to the binary |
| A7 | In a file and in a package the macro is refused, with the struct to write in its place |
| A8 | The build knows no `@schema`: a struct made by another macro and one made by `eval` are replayed by the same rule. What cannot be replayed (a struct with a constructor of its own, made so) is refused by name |

**2. The definitions of the own session (761)**

| # | Point |
|---|---|
| B1 | Two real prompts at once on one history file, each with a `main`, a helper, a constant and a struct of the same names, their inputs interleaved: each builds its own program, trimmed and quick |
| B2 | The same with definitions typed before `using TraitWorld` in both |
| B3 | An input of the history that was edited and not run is not built |
| B4 | Where it is not certain that a definition is this session's, the build says so with the definition's text, or refuses. No case found where a wrong program is built without a word |
| B5 | A name of the session that the program needs and the build cannot give is refused by name before the build's process starts |

**3. The streams (799)**

| # | Point |
|---|---|
| C1 | `fully_typed(f, …)`, `make_library` and `make_executable` give one verdict for a program that reads `stdin`, with the session's streams files, pipes and a terminal |
| C2 | A check that never reaches a stream costs the same: `err`'s `cost.sh` within its scatter, the first check of a program without printing within 1 % |

**4. A call that can only raise (752, 589)**

| # | Point |
|---|---|
| D1 | `t.dose` is refused at the user's line with the text the call raises, the columns named. A field that a struct does not have, too |
| D2 | `error("…")`, `throw(e)`, a helper that only raises and a function not yet written (`error("todo")`) stay |
| D3 | Report first: the four demonstrators, the examples of `intro/`, the target session, comp's packages. Every hit is read. The rule becomes a refusal only if no right program is hit |
| D4 | At the prompt the call raises as before |
| D5 | The checks' verdicts are otherwise unchanged: the corpus and the gates with their known failures only |

**All:** gates n275 to n278, about a minute each, each failing on the base; the library's and the two ports' tests; the oracles gates, lib, mbuilds, suites and corpus with known failures only.

*Nothing above this line is changed after the first run, but for the build's heads below.*

# What was found

**Heads.** Parts 1 and 2 were built and measured on julia 38e69505a4 with TraitWorld `unified` a36cf95; part 3 and part 4 on julia 308e704cce (`wt/chk4-julia`) with stage chk4 merged (22cef41). The oracles and the last sessions ran with stage prt (d6c1e96) and experiments `main` 4930c7ca merged too. Each log begins with its heads. Every run is on a compute node of the partition `priority`, shared.

## 2. The criteria, met or missed

| # | Outcome |
|---|---|
| S1 | **Met.** First try, quick in 13.6 s (the first of the depot) and trimmed in 36 s; text, `hist.png` and `fit.png` equal to the session's (`logs/session.log`) |
| S2 | **Met.** `wrong.csv`, `wrongtype.csv`, no file: one line each, exit 1, the same in both |
| S3 | **Met where the target session asks** (a build's check at a terminal: 6.60 s against 6.61 s, +0.0 %), and for `fully_typed` at a terminal (+1.6 %). **Missed for `fully_typed` in a session whose streams are files: +14.6 %** (5.64 s against 6.46 s): §5 says why (`logs/first.final.*.log`: TraitWorld d6c1e96 against the merged stage, by turns, 6 rounds) |
| A1 to A8 | **Met.** A2: `logs/session-opened.log`. A3, A4, A6: `logs/odd.log`, gate n275. A5, A7: TraitTables' tests and `logs/odd.log`. A8: gate n275 |
| B1, B2, B3 | **Met.** Gate n276. One session builds quick and the other trimmed, before and after the library's load; the edited line's case is built quick only |
| B4 | **Met as far as was looked:** no case found where a wrong program is built without a word. The build refuses where two candidates fit, and prints the text where it is not certain |
| B5 | **Met.** Gate n275 |
| C1 | **Met.** Gate n277: files, pipes, a terminal, and streams of a type of its own |
| C2 | **Met.** No printing: +0.2 % at files, +0.8 % at a terminal; `cost.sh` within its scatter |
| D1 | **Met.** `logs/raise.log`, gate n278 |
| D2 | **Met.** Gate n278, `probes/raises.jl` |
| D3 | **Met.** §6: no right program is hit, so the rule is a refusal |
| D4 | **Met.** `logs/raise.log` |
| D5 | **Met.** The oracles below |

**The oracles** (`../oracle-runs/sc2/`; julia 308e704cce, TraitWorld 8a2a157, experiments 47a48daf, the ODE port 7096a3a): gates 269 of 271, n75 and n130 fail as before; the library 28 of 29 files, `declsigs.jl` as before; mbuilds 4 of 4 without an error, outputs and pictures equal; suites: E-373's two files as before; corpus 365 of 484, the 119 known. The two ports' tests pass (`logs/ports2.log`). Each new gate fails on the base (`logs/n27*.base.log`).

## 3. `@schema` (758)

**What it is.** `@schema Visit t` (TraitTables, `src/schema.jl`) reads the columns of a table, or of several, defines the struct in the session and prints it. `@schema Visit t hour::Union{Missing, Int}` states a field; the others come from the table.
- **Several tables:** the columns that all have. Missing in one: `Union{Missing, …}`. `Int` in one and `Float64` in another: `Float64`. A text in one and numbers in another: `String`. Any other pair has to be stated. A column that not all have is left out, and a comment under the struct names it.
- **A column without a value** in any table has to be stated: `State it: `@schema S … b::T``.
- **At the prompt only.** In a file or a package it is refused, with the struct to write in its place: a program's types must not depend on a file that lies beside it when it is compiled. In a function, Julia's own error comes ("World age increment not at top level").

**How the others do it** (read at the source, 2026-12-24)
- F#'s `CsvProvider` (https://fsprojects.github.io/FSharp.Data/library/CsvProvider.html): the sample is a path, a URL or a text in the source. "By default, the CSV type provider checks the first 1000 rows to infer the types"; "If a value is missing in any row, by default the CSV type provider will infer a nullable"; what the parameter `Schema` states "will always take precedence". For a library "the sample file must be embedded in the compiled assembly".
- So the same inference and the same precedence. The difference: F# reads the sample at each compilation. Here the session reads it once, the struct is shown, and a build holds the struct, not the file.

**The mechanism in the build knows no `@schema`** (TraitWorld, `src/session.jl`).
- **A struct is replayed as the session holds it:** where no input writes it out, from its type, at the input that made it. That holds for any macro and for `eval`. The world ages of the name's bindings say which input that was, so a struct made again, in either way, is the one the session holds.
- **What cannot be replayed is refused by name before the build:** a struct with a constructor of its own that a macro made, a variable that is no constant, a function that `eval` made. On the base a quick build of each was written, and the program failed when it ran (`logs/base.log`, `logs/base2.log`).
- **Methods of others' functions for the session's types** (`Base.show(io::IO, v::Visit)`) are replayed. On the base they were left out of both builds without a word.
- **A file `include`d at the prompt** is replayed.

`logs/session.log`: the target session. `logs/session-opened.log`: the sample file is opened three times, each by the session's own process, and by none of the 16 others. `logs/odd.log`: names that are no identifiers, three tables, a struct made again by hand and by the macro, the refusals. `logs/after1.log` to `after3.log`: the cases of `probes/replay.jl`, each right in both builds or refused by name.

## 4. A build takes the definitions of its own session (761)

**The cause.** `_prompt_inputs` read Julia's history, which two prompts share by its file, and which also holds inputs that were edited and never run.

**The rule.** The library notes each input that its own prompt evaluates (the REPL's `ast_transforms`). An input is certain if it ran to its end after the library was loaded.
- **Inputs before the library's load, and one that ended with an error,** are uncertain. Such a definition is replayed only where the session holds it: the method, the type or the constant is compared with the text.
- **Where that cannot be decided,** the build prints the definition's text; where two candidates fit, it refuses.
- **A name that the program needs and no input defines** is refused by name before the build's process starts.
- **A method defined again** is replayed once, the last one. So an earlier `main` no longer brings what only it needed.

`gates/n276`: two real prompts at once on one history file. On the base (`logs/n276.base.log`) one of them built the other's `main` ("this is b"), and an edited line that was never run was built.

## 5. One verdict wherever it is asked (799)

**The cause.** The check takes a global at the value the session holds, except those that code of an `__init__` stores: those at the stored types. So it read `stdout` as a file where the session prints to a file. A build added Julia's own start (`reinit_stdio`) beside the program; `fully_typed` and `make_library` did not.

**The rule.** Every check of a program is made beside a start that only stores the types a process can find in `stdin`, `stdout` and `stderr`, and raises what Julia's start can raise. It is a function of a few lines that is checked and never run (`Start`, `src/fullytyped.jl`). `probes/start.jl` and `test/quick.jl` show that the code reached is the code reached beside Julia's own.

**What it costs** (`first.sh`, the base and the stage by turns, seven rounds, `logs/first.*.log`; TraitWorld 22cef41 against part 3):

*(At the merged heads the target's rows are the same within 1 %: S3.)*

| Program | Asked by | Streams | Base | Stage | |
|---|---|---|---|---|---|
| no printing | `fully_typed` | files / terminal | 0.47 / 0.35 s | 0.47 / 0.36 s | +0.2 / +0.8 % |
| no printing | a build | files / terminal | 2.36 / 1.85 s | 1.20 / 0.92 s | −49 / −50 % |
| `println("hello")` | `fully_typed` | files / terminal | 1.07 / 0.81 s | 1.09 / 0.85 s | +1.7 / +5.2 % |
| `println("hello")` | a build | files / terminal | 2.42 / 1.88 s | 1.24 / 0.93 s | −49 / −51 % |
| the target program | `fully_typed` | files / terminal | 4.92 / 5.57 s | 5.67 / 5.66 s | **+15** / +1.7 % |
| the target program | a build | files / terminal | 5.72 / 5.76 s | 5.69 / 5.71 s | −0.4 / −0.8 % |

- **The 15 %** is `fully_typed` in a session whose streams are files. The base checks 11,443 code instances there and 13,297 at a terminal: at files it does not check the terminal's code, which is why its verdict differed. The stage checks 13,391 in both.
- **The build's check of a small program is halved,** for Julia's start is no longer compiled for it.
- `cost.sh` (err's; five rounds, `logs/cost.log`): a warning's small case 0.49 s against 0.47 s, comp's first result 4.13 s against 4.18 s, within the scatter (4.12 to 4.49 s).

**Not covered: finding 784** (and 819, `readlines`). There the session's check of a *package* reads the build's replacements of Base, and precompilation reads Base's own. This rule is about the values of three globals in a program's check, and does not touch that.

## 6. A call that can only raise (752, 589)

**The rule** (`src/raises.jl`). In the program's own code (the module of the function asked about, and those inside it), a call is refused that raises at the types and constants it is given, where its method can return at others it takes.
- **That it does not return** is read from the check's record of the call.
- **That it raises, and what,** is read from the code it reaches, typed at the call's constants: down the call that does not return, to the `throw` or to the builtin that raises (a field that is not there, a place outside a tuple, a failed `::`). Code that the compiler may run (`:foldable`) is run, so the text is the call's own.
- **Nothing is said** where that code holds a loop, a `try`, or a call of the runtime that does not return: it may wait or end the program, which a right program may want.
- **No raise on purpose is refused:** `error("…")`, `throw(e)`, `exit()`, `@assert`, a helper that raises at every type its method takes, a function not yet written (`error("todo")`), and a raise that the function itself catches.

**How the others do it** (read at the source, 2026-12-24)
- Rust refuses a field that a struct lacks: `E0609`, "Attempted to access a nonexistent field in a struct" (https://doc.rust-lang.org/error_codes/E0609.html).
- Its lint `unconditional_panic` is an error by default, not a warning as the plan's §5c has it: "This lint detects code that is very likely incorrect because it will always panic, such as division by zero and out-of-bounds array accesses." The way out is to write the panic: "Consider … using the `panic!` or `unreachable!` macro instead in case the panic is intended." (https://doc.rust-lang.org/rustc/lints/listing/deny-by-default.html)
- So a refusal has a precedent, and so has the last line of the message: "if it is meant to, write the raise".

**The report over right programs, before it became a refusal** (`reports.sh`, `probes/report.jl`: every instance of concrete types that a run compiled of the own code, each asked as a program; `logs/report.*.log`)

| Programs | Instances asked | Places hit |
|---|---|---|
| The demonstrators' programs (w135: hello, table, ode, plot, report) | 45 | 0 |
| The target session, its own functions | 21 | 0 |
| The four ports' own code, under the target session and under their tests | 1,738 | 0 |
| comp's six typed packages and pnb1 to pnb5 | 629 | 0 |
| `intro.jl`, `tutorial.jl`, `strict.jl` | 305 | 5 |

- **The five hits, read:** each is an example that shows an error on purpose, and the script checks that it is raised: `colmap(uppercase, …)` (intro), `transform(uppercase, …)`, `fits(Circle(1.0); margin = 1)`, `fits(Circle(1.0); within = 42)`, `firstsample(Real[…])` (tutorial). No right program is hit.
- **What the report does not show:** the tests of TraitCSV and TraitMakie stopped at a package that the project lacks (InlineStrings, PlainPlots), so their instances are those up to there. `csvdf.jl` is upstream's CSV and was not run.
- **What the first runs of the rule taught** (`probes/raises.jl`, 28 small programs): a raise under the function's own `try` has to stay; and Base's parent module is `Main`, so "inside the program's module" must stop at a package's own root.

**The library's part.** A message is known when it is asked for only if the text depends on types and names alone. TraitTables now makes it so (`Schemas.nocolumn`), for `t.dose`, `t[:dose]`, `select`, `dropmissing` and `sortby`. Where the text is known only when the program runs, the entry names the exception and the place of the raise: "`positive(-1)` raises ErrorException, at …:32".

**Its limits**
- A call at a value that may be of several types is refused only if it raises at all of them. A column that may be `missing` used as a condition (the rest of 589) is not found.
- A raise that a caller catches is refused, if not caught in the function that makes the call.
- A call behind a loop in the callee is not found: it stays as it was, a raise when the program runs.
- `@enforce_fully_typed` and `@warn_not_fully_typed` do not count such a call: there the call itself raises, with its own message.

## 7. How to run

`bash gate.sh <log> n275 n276 n277 n278`; `bash session.sh` (the target session; `INPUTS=sessions/odd.jl` or `sessions/raise.jl` for the others); `bash pkgtest.sh <log> TraitTables TraitCSV`; `first.sh`, `cost.sh` and `reports.sh <programs|ports|docs|comp>` in a job of `tools-local/onnode.sh`. `env.sh` holds the trees.

**A trap for others:** `oracles.sh` finds its root from the path it is called by. Called as `wt/<stage>-exp/tools/…` it tests the workspace's merged library; called through the stage root's link `experiments/` it tests the stage's. The first run of the stage's oracles was of the first kind and is not kept.

## 8. Findings on the way

- **A foldable function whose error text is made with `join` is not evaluated in the check of a program,** though it is in the session and in the build itself: the check lays the build's replacement of `sprint` over Base's, and Julia does not run code that reaches such a method. The function's result is then not known, and right code after it is refused. TraitTables' `select` was, until its text was put together with `string`. The repair would be in `src/buildbase.jl`: replacements that give what Base's give, declared so (`Base.Experimental.@consistent_overlay`).
- **`println(io, v)` of a `Vector{String}`** was refused in a trimmed build before stage prt (`get(io, :typeinfo, Any)` is `Any`); not asked again since.
- **A `BuildError` at the prompt prints the library's own frames** under its message.
- **`make_executable` of a `main` that can only raise** said "it infers Union{}"; it now names the call.

## 9. comp at the merge (the main session)

`logs/comp/run.out` (TraitWorld 8a2a157, julia 308e704cce), against stage prt's: every verdict, pair, order and build is the same. Two times differ.
- **The first result with warnings: 4.67 s against 4.39 s.** The run prints to files, where the check now reads the terminal's code too (§5). At a terminal the target program's check takes 1.6 % more.
- **The first result with the warnings off: 0.069 s against 0.038 s.** The two builds compile the same functions (`quiet.sh`, `logs/comp-quiet/`). About 35 ms move from the script's own printing of numbers (43 ms before, 8 ms now) into the text of a `DomainError` (23 ms before, 57 ms now); the sum is the same. Which shared code it is was not looked for.
