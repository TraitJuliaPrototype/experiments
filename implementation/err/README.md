# E-973, stage err: what a built program does with an error, and what a build's refusal says

The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §2 and §3. The evidence it starts from: [`../ux1`](../ux1/README.md), groups C and G (findings 737, 738, 742).

**Builds:** julia `next` 62d9fc68ef (`wt/ops-julia2`) is the base; the stage is julia `err` (`wt/err-julia`) with TraitWorld `err` (`wt/err-tw`, from `unified` 2c0ffdd). The ports are those of ux1 (`wt/ux1-root`).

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

REFUSALS_SECTION
