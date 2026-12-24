# E-979, stage prt: a program that prints an array, a dictionary, a tuple or a table builds, and prints what the session prints

The rule under test: [the typed surface, §4](../../../writeup/plans/2026-12-24-typed-surface.md). The evidence it starts from: [`../surf`](../surf/README.md) §3 (finding 762) and [`../err`](../err/README.md) (finding 763).

**Builds:** the base is julia `next` 38e69505a4 (`wt/err-julia`, not changed by this stage) with TraitWorld `unified` cb300b1. The stage is TraitWorld `prt` (`wt/prt-tw`) and the ports' branches `prt` (`wt/prt-root`).

# What decides, written before the first run of a change

*Nothing between this line and "What was found" is changed after the first run.*

1. **The cases.** Every type of `../surf/print.jl`; a TraitTables table, its schema and its description; the summary of a solution (TraitDifferentialEquations); a figure (TraitMakie). Beside them: nested arrays, dictionaries, tuples and pairs; wide and long arrays (the `…`), matrices and arrays of three dimensions; `missing` and `nothing`; `Vector{Any}`; `Float32`; empty ones.
   Each by `println`, `print`, `string` and interpolation, `repr`, `show`, `show` with `MIME"text/plain"`, `join` (where the value can be iterated), and by an `IOContext` whose `:compact` and `:limit` the program sets.
   **Met** if each is built and run, and its text is the session's to the letter. A text that differs is listed with its reason; a case that does not build is listed as missed.
2. `readlines(file)`, `eachline(file)` and `for line in eachline(io)` build and run right: the same lines as the session's, for a file with and without a last newline, with `\r\n`, empty, and with `keep = true`. The file of `eachline(file)` is closed.
3. The check (`fully_typed`) and the build agree on each case of 1 and 2: none passes the check and is refused by the build, or the reverse.
4. The target session's binary (`../sch/sessions/target.jl`) grows by at most 3 %; the smallest report's cost (`../err/cost.sh`, `small.jl`) grows by at most 5 %.
5. Plain code in a session is unchanged: no method of Base is added, removed or replaced in a session with the library loaded, before and after a check; the results of `../err/plain/` are those of the base. Julia's own `--trim` without the library is unchanged.
6. The rule itself: every reader of a property in Base, the standard libraries a CSV-to-plot program loads, and the ports is listed, with whether the rule holds there. Where it does not, what is done is said. If a session and a binary can print a different text because of the rule, the rule is wrong.
7. The gates n273 and n274 pass with the change and fail without it. The library's tests and the oracles (gates, lib, mbuilds, suites): known failures only.

# What was found

The final state: TraitWorld `prt` (`unified` 22cef41 merged) on julia 308e704cce (`wt/chk4-julia`; `next`, not changed here), TraitTables `prt`. The base of the sizes and costs: TraitWorld 22cef41 on the same julia. The base of the counts of cases: TraitWorld a36cf95 on julia 38e69505a4.

A program prints arrays, matrices, dictionaries, sets, tuples, named tuples, pairs, structs, types, tables, a solution and a figure as the session does, and reads a file's lines. The target session's program with prints on the way (`target.jl`, "printing") builds; its output is `logs/printing.txt`.

## The criteria

| | Outcome |
|---|---|
| 1. The cases | **Met for values whose types the program knows: 1523 of 1523 texts are the session's to the letter** (1288 of `cases.jl`, 235 of the ports' types), with `stdout` a file, a pipe and a terminal. The base's check passes 334 and 104 of them. **Different, by the rule, for elements of unknown type and types known only as the program runs** (`open.jl`: 399 of 559 the same; listed below). **Missed: `VersionNumber`** (13 cases, refused by check and build; also refused before) |
| 2. Lines | **Met**: 21 programs on 6 files, 338 lines the same (`lines.jl`) |
| 3. Check and build agree | **Met for programs**: all 2103 passing cases build. The refused cause, given to the build without the library's check, is refused there too (`refused.jl`). **Not for a module in `@enforce_fully_typed`** that calls `readlines`: below, "A strict module" |
| 4. Costs | **Met**: the target's binary 10 102 392 to 10 360 720 bytes, +2.6 % (stripped +1.6 %); the smallest report 0.47 to 0.38 s, −19 %. **Not in the criterion, and dearer:** the first report of a package whose code prints (`ttfx`), 4.1 to 5.0 s |
| 5. Plain code | **Met** as far as run: before and after a check no method of the session is gone or changed, no setting of a function differs, the texts are the same (`plain.sh`, gate n273). The new methods are of functions the files add. `../err/plain/` was not run again: it runs without the library, and this stage changes no file of Julia |
| 6. The rule | **It holds for every reader in Base, the standard libraries and the ports**, but for those listed below. No text differs because of it. **One thing it changes:** a property of another type than the reader's default raises in a build where a session goes on, so a program's own reader can end in an error only in the binary |
| 7. Gates, oracles | n273 (74 s) and n274 (60 s) pass, and fail on TraitWorld a36cf95. Oracles on the final state: gates 265 passed, n75 and n130 known; mbuilds pass; lib: `declsigs.jl` known; suites: E-373's 2 files known, **and TraitDifferentialEquations' test "a wrong signature is refused", 3 failures**: not this stage's (below, 822) |

## The rule, and where it does not hold

*In a build, a property of an `IOContext` is read at the type of the default its reader gives (at a default that is a type: a type), and written without making a `Pair` type from the value.*

| Reader | What is done |
|---|---|
| `:compact`, `:limit`, `:color`, `:module`, `:typeinfo`, `:displaysize`, `:unquote_fallback`, `:backtrace`, `:maxssaid` in Base; Dates, Printf, StyledStrings, InteractiveUtils, SparseArrays | The rule holds: Base asserts the default's type itself at nearly each |
| A default `nothing` (`:typeinfo` in strings/io.jl, `:last_shown_line_infos`, `:stacktrace_types_limited`, `:force_fancyprint`, StyledStrings' faces) | The reader expects anything: the value is given untyped, and a use of it that needs a type is refused |
| `:SHOWN_SET`, `:unionall_env` | Never read by `get`: iterated over and compared by `===`. Nothing to do |
| `haskey`, then `io[:displaysize]` | Base asserts the read; `haskey` is a `Bool` |
| `:SOURCE_SLOTNAMES` (default `false`, holds a `Vector{String}`) | Against the rule. Only Julia's printing of its own code reads it, which no program reaches |
| `get(f, io, key)`, `io[key]` in a program | Not covered: `Any`, as before |
| The ports | Read no property |

**The rule did not suffice where only `IO` is known of the stream** (`stdout`). There `get` and `haskey` are operations of the contract `IO`, with the declared result `Any`. The build states their results by declared signatures (traits §10.4), applied as a setting for the check's duration and in the build. No change to Julia was needed. Their natural home is Base's own declarations.

## What else had to go

- **"Drop `inferencebarrier`" is wrong as a rule for all of Base.** `collect` asks inference with it for the type of an iterator's elements; as the identity it gave programs that raised `cannot convert a value to Union{}`. The printing functions that use it are laid over one by one.
- **A type's name** is made when the program is built, by Base's own printer in the world before any replacement. A type known only as the program runs is named without its module (`Pt`, where a session prints `Main.Cases.Pt`). That includes `println(T)` and `"$T"`: a type loses its name through varargs.
- **Elements of unknown type** (`Vector{Any}`, fields typed `Any`) print by the errors' printer: numbers, strings, symbols, `nothing`, `missing`, tuples, common vectors as in a session; any other as `Name(…)`.
- **`EachLine.ondone`** (763). *A struct's field typed `Function` that the struct's code calls.* A build stores a mark for Base's two cases, and carries a function of the program's own in the type of the stream. A scan of every struct of Base, the standard libraries and the ports (`structs.jl`, `logs/structs.log`) finds one other field declared `Function`: `Dates.DateFunction.f`. Fields typed `Any` that are called: `Base.AsyncCollector.f` (`asyncmap`). A CSV-to-plot program uses neither.
- **A table**: TraitTables' printing loop handed its columns over as `Column`, against its own rule (`compiled_for`). The port follows the design (its branch `prt`).
- **The cost of reading the files.** The first version cost 0.95 s for the smallest report against 0.65. The library now reads and lowers its two files when its image is made.

## The texts that differ (`open.jl`)

| Value | Session | Binary |
|---|---|---|
| in a `Vector{Any}`: a struct, a dictionary, a named tuple, a matrix, a `Vector{Float32}`, a `BigInt`, a complex, a rational, a value with its own `show`, a float range | the value | `Pt(…)`, `Dict{Int64, Int64}(…)`, … |
| a type held in a variable of type `DataType` | `Main.Cases.Pt` | `Pt` |
| a function, `show` with `text/plain` | `sin (generic function with 15 methods)` | `sin` |
| an array that contains itself, `text/plain` | a second header in the cell | `Any[#= circular reference @-1 =#]` |

## A strict module (`module.jl`)

`readlines` in a module in `@enforce_fully_typed` passes in a session, and is refused while the package is precompiled and in a build that includes the module. This is finding 784's pattern: those processes check against Base's own code, a session's check against the build's. This stage adds the case. Printing an array there passes in all three.

A session's *first* package check did not see the replacements at all: it took its world before the files were read (`_check_methods`). Repaired.

## For finding 808 (a quick binary with these replacements)

All replacements are in `src/build_errors.jl` and `src/build_io.jl`, loaded by the one call `trim_errors!`. `build_io.jl` needs `closed_verify_world!` to have been called: a type's text is made in that world. Julia's build script calls it with or without `--trim`.

## Findings

| | |
|---|---|
| 810 | 762 repaired: the rule, declared results of `get` and `haskey` at `IO`, type names made at build time |
| 811 | `get(io, key, default)` and `haskey` at `IO` are operations of a contract with result `Any`; the build's declared signatures belong in Base |
| 812 | `inferencebarrier` is part of the meaning of `collect`; it cannot be dropped for all of Base |
| 813 | A type known only as the program runs prints without its module, also by `println(T)` and `"$T"` |
| 814 | 763 repaired. Of its pattern remain `Dates.DateFunction.f` and `Base.AsyncCollector.f` |
| 815 | `VersionNumber` cannot be printed by a program: `prerelease` is a tuple of unknown length |
| 816 | A generated function whose generator raises takes its other branch (`if @generated … else`) without a word. Not checked against v1.13.2 |
| 817 | `Core._call_in_world` has no effect inside a generator; `_call_in_world_total` has |
| 818 | A session's first package check read Base without the build's replacements. Repaired |
| 819 | `readlines` in a strict module: passes in a session, refused in precompilation and in a build (784's pattern) |
| 820 | TraitTables' `show` broke the port's own rule (`compiled_for`). Repaired in the port |
| 821 | The first report of a package whose code prints costs 0.9 s more: the check now follows the printing it refused before |
| 822 | TraitDifferentialEquations' test "a wrong signature is refused" expects what finding 740's rule (stage chk4) now accepts, a right-hand side that returns `du`. The base gives the same (`logs/ret-base.log`) |

824 and 823 are not used.

## Rule choices that change what users see

- In a build, a property whose value is of another type than the reader's default is a `TypeError` that names the property. A session goes on with the value.
- In a binary an element whose type the program does not know prints by its type's name, `Pt(…)`.
- A function prints by its name in a binary, without a count of methods.
- Strings with annotations are joined as plain strings in a binary.

## How to run

Each script's first lines say its command. `check.sh`, `build.sh` (`cases.jl`); `ports.sh <out> ports.jl` and `open.jl`; `lines.jl`, `target.jl`, `refused.jl`, `module.jl`, `structs.jl` by `j.sh`; `plain.sh`; `cost.sh`.

## At the merge (added by the main session)

- **822 is repaired:** TraitDifferentialEquations 7096a3a. Its two tests that expected a refusal now check the rule of 740.
- **The suites ran again, now on this stage's own library** (finding 880: before, they ran on the merged one): the ODE port's tests, the forks' and NetworkDynamics' subset, known failures only. The corpus: 365 of 484, 119 known. The record: known lines only (`../oracle-runs/prtm`).
- **`comp`'s five packages:** the same verdicts, pairs, orders and builds as before the stage (`logs/comp`).
