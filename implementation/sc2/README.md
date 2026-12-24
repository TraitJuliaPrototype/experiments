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

