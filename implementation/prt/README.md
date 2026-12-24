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

*(in progress)*
