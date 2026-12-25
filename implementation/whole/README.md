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

