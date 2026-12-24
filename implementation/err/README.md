# E-973, stage err: what a built program does with an error, and what a build's refusal says

The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §2 and §3. The evidence it starts from: [`../ux1`](../ux1/README.md), groups C and G (findings 737, 738, 742).

**Builds:** the base is julia `next` 62d9fc68ef (`wt/ops-julia2`) with TraitWorld `unified` 2c0ffdd. The stage is julia `err` 38e69505a4 (`wt/err-julia`) with TraitWorld `err` (`wt/err-tw`), which holds `unified` 509b97d (stages chk3 and bin). ux1's session runs on ux1's ports; the session of stage sch (`target`) on the ports' heads of that stage (TraitCSV 46fa247, TraitTables 698cdcd, TraitMakie 7c6fdce, TraitDifferentialEquations 6dd0ccd). The refusals' table, the gates and the library's files ran at TraitWorld cb300b1; the sessions, binaries and costs at 0412da2, one commit before, which differs only in which cause a report names.

# What decides, written before the first run of a change

*Nothing between this line and "What was found" is changed after the first run. (The first commit to the compiler was written before this section, and had not been compiled or run.)*

**Errors**
1. ux1's final session without its `try … catch`, `main(args::Vector{String}) = (analyze(args[1]); 0)`, builds, and gives one readable line on stderr and exit 1 for each of: a missing file, a wrong schema, a wrong type, too few arguments. The frames come with `JULIA_BACKTRACE=1`.
2. Each of these handlers builds, and prints what the session prints: `showerror(stderr, e)`, `sprint(showerror, e)`, `println(stderr, e.msg)` of a caught `e`.
3. `@error`, `@warn` and `@info` in the program's code print one readable line in the binary, or the build says that they do not.
4. The binary of ux1's final session grows by at most 5 % (stripped or not, as `make_executable` writes it).
5. A caught error of a type that no flow counted, and one whose `showerror` the build cannot compile, still prints its type and its message; no fields are dumped.

**Refusals**
6. Each of ux1's three refusals (attempts 2, 3 and 4) has at most three entries and at most 25 lines, and names the cause that ux1's README found by hand.
7. The set of refused programs does not change through the report's rewriting, and no cause is lost: every call of the full list is under an entry, counted; the full list is printed on request. Test set: ux1's refusals, its ablations, w159's thirteen programs, comp's.
8. A warning of `@warn_not_fully_typed` costs at most a tenth more than on 2c0ffdd (`../rep/small.sh`, `ttfx.sh`).

**The flag**
9. A session of plain code, a plain package and Julia's own `--trim` without the library are unchanged: the same binary's behaviour and the same refusals of `test/trimming`'s programs on both builds; the same methods in a session with the library loaded.
10. The full oracles, with known failures only.

# What was found

## 1. Why a build refuses `showerror(io, e)`

- A caught value is `Any` for inference. Julia's session dispatches on it; a closed build has to know every type it can have.
- The build knows the whole program: each `throw` it compiles, and what the runtime raises by itself. That is the rule by which it knows the members of a trait by their use (compiler §7.6). So the same rule serves here.

**The alternatives, and what each cannot do**

| Alternative | What it cannot do |
|---|---|
| (a) **Chosen: `Exception` and `AbstractString` are sets by use in a build.** The members are the types the program's code raises or forgets, and the runtime's own list | An `Any` field of an error is still of unknown type: §2, "Any fields" |
| (b) Every abstract type of the program is a set by use | Runs away: `Any`, `IO`, `Function` and `AbstractArray` take members on nearly every line, and each call at them branches over all |
| (c) Read each `Any` field as the union of the types stored in it | Not sound where a field is set by `setfield!` or by the runtime; grows with the program. Kept out |
| (d) Branch over every `showerror` method there is | Compiles the printing of every loaded package, and still finds no method for a type that has none |
| (e) A contract on `Exception`, `msg::String` in Base | Changes plain packages; decided against before this stage |
| (f) Render a `LazyString` when it is thrown | Costs on paths where the error is caught and dropped, and changes when `show` runs |
| (g) Leave the call to run time and print the fields if it fails | A trimmed binary has no code to dispatch to: it is the dump ux1 saw |

## 2. The choice: what a build does with an error

- **Members.** A type the program throws is counted where it is thrown. A value thrown from a place of unknown type (`throw(x::Any)`, `Task.result`, `CompositeException`'s list) counts every exception type the program's code puts in such a place. The runtime's own
  (`BoundsError`, `UndefVarError`, `MethodError`, `StackOverflowError`, …) are a fixed list (`RUNTIME_RAISED`).
- **A thrown value that is no exception** (`throw("text")`) adds its type to what a handler may hold. Where its type is unknown and need not be an exception, the caught value stays `Any`, and the printing goes by the erased printer.
- **`rethrow`** raises what is already counted.
- **Calls at a caught value** branch over the members: `showerror(io, e)`, `sprint(showerror, e)`, `"$e"`, `e.msg`.
- **`Any` fields and the parts of a `LazyString`** are printed by one printer that asks for the type at run time: numbers, strings, symbols, types, functions, ranges, tuples and arrays of those print as in a session. A value of any other type prints as `Name(…)`: its type, never its fields.
- **The fallback.** Where a program's own `showerror` cannot be compiled, the build says so in a warning, and the error prints as `Name: message` (the message, where it has a field `msg` that is a string). The type and the message are not lost.
- **`main`.** The driver catches what leaves `main`: one line `ERROR: …` by `showerror` on stderr, exit 1. The frames come with `JULIA_BACKTRACE=1`, as in Rust. `make_library`'s functions are not touched: an error that leaves one is the caller's.

**What it cannot do**
- A value of a user's own type in an `Any` field prints as `Name(…)`.
- `showerror(io, e, bt)` prints without the frames; `MethodError` prints its first line, without the candidates; hints (`register_error_hint`) are not printed.
- `LoadError` and `InitError` are not in the runtime's list: a binary loads no code.

## 3. What the build takes away without a word

The build replaces parts of Base and the standard libraries (`test/trimming/juliac-trim-base.jl`, `juliac-trim-stdlib.jl`). Given back by this stage: log messages, and what an error says. The rest, none of it said to a user:

| Taken away | What a user sees |
|---|---|
| Deprecation warnings (`depwarn`) | nothing is printed |
| Type names in printing | shortened: no module, no alias |
| `show` of a struct without a method of its own | made per type, for the types the program prints |
| Styled strings | print without styles |
| Error hints, and the candidates of a `MethodError` | not printed |
| An error in an `atexit` function | printed raw |
| The active project, `Pkg`, the profile listener | absent |
| `__init__` of `Pkg`, `StyledStrings`, `Markdown`, `JuliaSyntaxHighlighting` | not run |
| Temporary files and directories | not removed at exit |
| The number of BLAS threads from the machine | left as the library starts |
| `stdin`, `stdout` as sockets | read and written as plain files |
| A logger of one's own (`with_logger(MyLogger())`) | not called: the message is one line on stderr. `NullLogger` and the least level are kept |

## 4. Log messages

`@error`, `@warn` and `@info` in the program's code print one line on stderr: `Error: it failed (exception = ArgumentError: no column "conc", n = 3)`. Messages of Base's own code stay off, as before.

## 5. The check and the build did not agree (finding 760)

- **The pattern:** the session's check passed programs that the build refuses. A build's replacement such as `show(io::IO, x)` hid, for the check, every more specific method of Base and of the program. The build compiles the more specific one.
- **The rule:** a build sees one method table, in which a replacement takes the place of the method with the same signature, and every other method stands. The check now reads its tables so (`BuildMethodTable` in `Compiler/src/methodtable.jl`).
- **The cases:** `show(::IOBuffer, ::String)`; a program's own `showerror` that no build can compile: 16 refused calls after a check that passed (build 2, before the change).

## 6. What a refusal says

**The rules of the report** (`src/causes.jl` in the library):
- **One entry per cause.** From each refused call the tracer follows the argument that is not known back to the statement that made it: through assignments, results, fields, containers, and from an argument to the call that gave it. Calls with the same origin are one entry, with their count.
- **The entry names the program's line.** Where the value is made in a library, the entry names the program's call that reaches it, then the library's line.
- **The repair is code to write**, where a rule knows it: an assertion with the type the session ran it with, a declared field or argument, `const`, `collect(skipmissing(x))`, a comprehension in place of `map`.
- **A name that is not defined** is called that, with the nearest name that is.
- **Nothing is lost.** Every refused call is under one entry; the full list is `fully_typed(main, (Vector{String},)).sites`, and the report's last line says so.
- **The library's own methods** are not called a pirate's.
- The tracer runs inside the check, with the check's own inference, so it reads the types the build reads.

**ux1's three refusals, before and after** ([`logs/attempt-2.log`](logs/attempt-2.log), `attempt-3`, `attempt-4`; before: `../ux1/logs/`):

| Attempt | Before | After | The cause named |
|---|---|---|---|
| 2 | 9 calls, 93 lines | 2 entries, 12 lines | `t["group"]` is a `Column`, known only by its trait; `floats(t, "conc")` reaches a cell typed `Any` |
| 3 | 5 calls, 42 lines | 1 entry, 7 lines | `conc` may hold `missing` |
| 4 | 14 calls, 168 lines | 1 entry, 7 lines | `fits = map(…, groups)` is a `Vector` |

Attempt 3, before (the first of five such entries):
```
  REPL[16]:12  Base.Generator(::var"#analyze##2#analyze##3", ::Vector)
      argument 2 is Vector
      ← `map` returns Vector at map(::var"#analyze##0#analyze##1"{Vector{Union{Missing, Float64}}, Vector{Int64}, Vector{String}}, ::Vector{String})
      ← `collect_similar` returns Vector at collect_similar(::Vector{String}, ::Generator{Vector{String}, var"#analyze##0#analyze##1"{…}})
      ← `_collect` returns Vector at _collect(…)
      ← the result of a call dispatched when it runs: `_similar_for(…)` is Any
      (give the values concrete types (a typed field or container, a function barrier), or type them by a trait that declares the result)
```
After:
```
ERROR: BuildError: main(::Vector{String}) is not fully typed: a build refuses 5 calls it cannot resolve, for 1 cause

  REPL[6]:4  `log.(conc)` is one of `Union{Vector{Missing}, Vector{Union{Missing, Float64}}, Vector{Float64}}`, not a concrete type; `conc` may hold `missing`
      → pass values that hold none: `collect(skipmissing(conc))`, or `Float64.(conc)` where the missing ones are left out already
      5 calls are refused because of it, as `Base.Generator(::var"#analyze##2#analyze##3", ::Vector)`
```

**The other programs** (ux1's ablations, w159's thirteen, comp's): [`logs/refusals-base.txt`](logs/refusals-base.txt) against [`logs/refusals-stage.txt`](logs/refusals-stage.txt), one log per program beside them; `refusals/table.py` prints this table. 28 more are fully typed on both.

| Program | Base | Stage | Lines, base to stage | Entries | Every call under one entry | The full list |
|---|---|---|---|---|---|---|
| `a-function-never-written` | refused 1 + 0 | refused 1 + 0 | 22 to 8 | 1 | true | the same |
| `columns-as-read` | refused 4 + 0 | refused 4 + 0 | 46 to 12 | 2 | true | the same |
| `columns-converted` | refused 3 + 0 | refused 3 + 0 | 27 to 8 | 1 | true | the same |
| `comp-typed` | refused 1 + 0 | refused 12 + 0 | 16 to 11 | 2 | true | 1 gone, 12 new |
| `error-of-ones-own` | refused 1 + 0 | refused 1 + 0 | 21 to 8 | 1 | true | the same |
| `map-do` | refused 1 + 0 | refused 1 + 0 | 15 to 8 | 1 | true | the same |
| `missing-not-converted` | refused 3 + 0 | refused 3 + 0 | 23 to 8 | 1 | true | the same |
| `msg-as-declared` | refused 1 + 0 | ok | 22 to 10 | 0 | true | 1 gone, 0 new |
| `println-a-named-tuple` | ok | refused 1 + 0 | 17 to 8 | 1 | true | 0 gone, 1 new |
| `println-a-vector` | ok | refused 1 + 0 | 17 to 8 | 1 | true | 0 gone, 1 new |
| `schema-in-a-struct` | refused 1 + 0 | refused 1 + 0 | 21 to 8 | 1 | true | the same |
| `show-the-table` | ok | refused 0 + 1 | 12 to 13 | 0 | true | 1 without a method, listed as before |
| `showerror` | refused 1 + 0 | ok | 22 to 10 | 0 | true | 1 gone, 0 new |
| `types-given-as-a-vector` | refused 1 + 0 | refused 1 + 0 | 22 to 8 | 1 | true | the same |

`refused a + b`: `a` calls that cannot be resolved, `b` that no method takes.

- `showerror` and `msg-as-declared` pass now: that is Part 1.
- `println-a-vector`, `println-a-named-tuple` and `show-the-table` passed the base's check, and the base's own build refused them (6, 2 and 2 errors): §5. The check now says it before the build.
- comp's program: the base's check named one call, its `showerror`. The base's build of it without that handler refuses 24 calls: the same 12, each at two instances.

# The criterion, met or missed

| # | Result | Log |
|---|---|---|
| 1 | **Met**, for ux1's session and for sch's with `main(args) = (analyze(args[1]); 0)`. The same lines from a bundle, moved and run with an empty environment | `binary-no-handler.log`, `binary-target-no-handler.log`, `binary-target-bundle.log` |
| 2 | **Met.** Ten handlers over 26 errors: 178 of 260 texts are the session's to the letter; the other 82 differ as below | `check.log`, `build.log`, `compare.log` |
| 3 | **Met** | `compare.log` (`by_log`), `binary-target-any-handler.log` |
| 4 | **Met:** +4.3 % (9,937,280 against 9,528,368 bytes; stripped +3.3 %). sch's session: +3.4 % (10,079,072 against 9,743,784) | `binary-*.log` |
| 5 | **Met** | `compare.log` (`odd`, `holds`) |
| 6 | **Met** | `attempt-2.log` to `attempt-4.log` |
| 7 | **Met for the report** (no call lost, each under one entry). **The set of refused programs did change:** two pass by Part 1, and three are refused that the build refused already | `refusals-*.txt`, gate n267 |
| 8 | **Missed for the smallest case:** `../rep/small.jl` 0.45 s to 0.51 s, +13 %, once in a session. Met for comp's first result: 5.1 s to 4.5 s | `cost.log` |
| 9 | **Met.** Julia's own `--trim`: the same output and exit codes, the same two refused calls of a handler, sizes within 0.3 %. A crash trace has one frame more (`__program`). A plain session prints the same but for the order of equally near candidates of a `MethodError`, which varies between builds | `plain.log` |
| 10 | **Met.** Known failures only. Gates 259 of 261 (known: n75, n130), the library's files 27 of 28 (known: declsigs), `mbuilds` 4 of 4: at TraitWorld cb300b1. The corpus (347 of 457, 110 known), suites, base, scan, record and `sagc`: at 0412da2, one commit before it, which changes only which cause a report names | `oracles.log` |

**Where the binary's text differs from the session's** (`compare.log`): type names without their module; `Name(…)` for a user's value in an `Any` field; no frames in a `TaskFailedException`; an error whose `showerror` cannot be compiled prints by its name; `FieldError` without its last sentence; the format of log messages.

**Why the smallest warning costs 0.06 s more:** the session reads one more file of the build's replacements (`src/build_errors.jl`, 51 definitions) at its first report. The report itself costs the same (a second one: 21 ms on both). The repair is the overlay table written into the library's image, which would also take away the 0.2 s the base spends on Julia's two files; that needs the functions those files add to Base to live in a module of the library.

**The five packages of `comp`** (`logs/comp/`, run by the main session at TraitWorld cb300b1 and julia 38e69505a4, against [`../chk3/logs/comp`](../chk3/logs/comp)): the same texts for every pair, the same verdicts, `pass-not-build` equal in each program; the one entry that passed and did not build (`section!`, whose handler prints a caught error) builds.

# Findings

| ID | Finding |
|---|---|
| 760 | The session's check passed programs that the build refuses: an overlay method hid more specific methods. Fixed (§5) |
| 761 | Two prompts open at once share one history file, and a build replays inputs of the other session: `make_executable` can silently build the other session's `main`. Not fixed; the repair is that the build takes the prompt's own entries (`_prompt_inputs`), not those of the file from `start_idx` on. The sessions here run with a history of their own |
| 762 | `println` of a `Vector{Float64}`, of a `NamedTuple` or of a table does not build: Julia's array printing reads `get(io, :typeinfo, Any)`, and `Pair` is made from types read at run time. The check says so now; the binary still cannot print them |
| 763 | `readlines` and `eachline` do not build: the field `EachLine.ondone` is a `Function`. The same on the base |
| 764 | comp's program does not build once its handler is taken away: array printing (762), and a closure's type that a declaration does not cover. The base's check did not say so |
| 765 | An option whose type is the library's makes the compiler compile its own `closed_check` again in each session (175 ms): the compiler runs in the world of Julia's image, where a method instance made later does not hold. Repaired by a field of the check. Any other call of the library into the compiler with a type of its own has the same cost |
| 766 | A value raised across tasks that is no exception becomes an `ErrorException` with its text in a build |

# Rule choices (mine)

- In a build made by `make_executable` or `make_library`, and in the check that answers for it, a caught value is one of the errors the program can raise (`Exception`, a set by use). Julia's `--trim` without the library does not change.
- An error that leaves `main` prints as `ERROR: ` and its `showerror` on one line, exit 1; the frames with `JULIA_BACKTRACE=1`.
- A value of unknown type in an error prints as `Name(…)`, never its fields.
- An error whose `showerror` cannot be compiled is a warning of the build, not a refusal; it prints as `Name: message`.
- Log messages are one line on stderr; a logger of one's own is not called.
- `builds_ahead`: an entry that prints a caught error is asked whole, since the call alone cannot say which errors reach it.

# What is not met of the plan's §2 and §3

- **§2, "`showerror`, `sprint` and `e.msg` build":** met, except for an error whose own `showerror` cannot be compiled, which prints by its type and message.
- **§2, "what a build takes away without a word is a fault of the build":** met for errors and logs. The rest of §3's table is listed here and still not said to a user.
- **§3, "the entry ends in code":** not where the value is made inside a library, as `floats(t, "conc")` in attempt 2: the entry says that no type written here reaches it. Nor where the session never ran the call: it ends in `::T`.
- **§3, one cause at the user's value:** a value that the program hands to a library and that the library takes apart is named at the library's line (`types-given-as-a-vector`: `iterate(types)`, not the `types` the user gave).
- **§3, calls that no method takes** (`show-the-table`) keep their old, longer form.
- A warning of the smallest program costs 13 % more, not 10 % (criterion 8).

# How to run

All through `tools-local/onnode.sh`; the roots `wt/err-root` (ux1's ports) and `wt/err-root2` (sch's) are projects over the stage's library.

- A session and its binary: `session.sh <label> <inputs.jl>`, then `binaries.sh <label>`; as a bundle: `bundle.sh`.
- The handlers: `errors/check.jl`, `errors/build.jl <dir> uncaught all`, `errors/compare.jl <dir>`.
- The refusals: `refusals/run.sh base|stage`, then `python3 refusals/table.py`.
- The flag: `plain/run.sh`. The cost of a warning: `cost.sh`.
- Gates: `n265_errors_known`, `n266_errors_printed`, `n267_refusal_causes`.
