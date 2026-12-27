# opt (E-1013): `Option{T}`, a value that may be missing, as one type

**The question:** can a table's column with missing cells have cells of one type, so that fully typed code over `Vector{T}` holds for it, without a cost to plain code? The design and its probes: [DESIGN.md](DESIGN.md) (part 1). This page is part 2, the build.

**The answer:** yes. The demonstration session prints, compiles and takes the same (50 s), and its binary writes the same bytes. `describe` of 10^7 rows takes 92 ms where it took 2,350. Plain code is compiled and runs as before, but for one case: `ismissing` of a cell typed `Any`. The ports did not get shorter (40 lines more in their code, most of them the border and its pages).

**Trees:** julia `opt` a7867d742d (from `next` 6ae09a5637), TraitWorld e5f10ba, TraitTables 1167d9a, TraitCSV 6e96d88, TraitMakie 54c8492. "Before": `next` 6ae09a5637 and the merged packages of stage `own`.

## What there is

- **`Base.Option{T}`** (`base/essentials.jl`, `base/option.jl`), public, not exported by Base; TraitWorld, TraitTables and TraitCSV export it. Its docstring is the page.
- **The columns:** `TraitCSV.read` gives `Vector{Option{T}}`; a schema's field is `conc::Option{Float64}`; a field `Union{Missing,Float64}` is refused, and the message names the other form.
- **The border:** `table("a" => v)` and `addcolumn!` take a `Vector{Union{Missing,T}}` and make `Option`s. `DataFrame(t)`, `CSV.write` and every reader by Tables.jl get the union back (`TraitTables/ext/`), as does `TraitTables.plaincolumns(t)` (`logs/border.log`: 10 of 10). **A bare column in a `DataFrame` stays a hazard:** `dropmissing` keeps all 3 of 3 rows. The page names it and the conversion, `coalesce.(t.conc, missing)`.

## Plain code (the condition for the place in Base)

- **What Julia knows of it** (`probe/widen.sh`, 871,663 calls in 109,942 instances after the demonstration's steps 1 to 6):

| How `Option` is compared with another value | calls that Julia knows less about | log |
|---|---|---|
| methods `==(::Option, ::Any)` | 88 | `widen-wide.log` |
| the narrower `==(::Option{T}, ::T)`, the brief's | 88, the same | `widen-narrow.log` |
| **a test in Base's fallbacks of `==`, `isequal`, `<`, `<=`: built** | **15**, none in the compiler, all of `<` and `<=` | `widen-fallback2.log` |

  The 15 are inherent: a value typed `Any` may be an `Option`, and `<` then gives an `Option{Bool}`. Each is a comparison of an `Any` with a `Module` or the like. Why the narrow form does not help: at an `Any` both forms are one matching method more. Gate n380 holds it.
- **Compiled and run** (`logs/plaincode.log`, `logs/df.log`):

| | before | with the stage | v1.13.2 |
|---|---|---|---|
| start, least of 9 | 192 ms | 194 ms | 174 ms |
| first use of ordinary code | 3.46 s | 3.48 s (0.6 % more instructions) | 3.15 s |
| CSV and DataFrames, first use | 5.09 s, 104 instances | 5.11 s, 104 | 5.25 s, 105 |
| 17 of 19 small loops | | within 5 % | |
| `coalesce.(union, 0.0)`, a cell | 0.40 ns | 0.43 | 0.43 |
| **`count(ismissing, v)` of a `Vector{Any}`, a cell** | **0.27 ns** | **1.32 ns** | 0.27 |

  The last is the type's own cost: a cell that is not `missing` may be an empty `Option`, so its type is read. A column typed by a union is as before.

## The CSV session (`probe/session.jl`; `logs/session-before.log`, `logs/session.log`)

78 steps, by a schema and without. 74 end as before. Four change, all of them by the design:

| Step | Before | Now |
|---|---|---|
| `sum(t.conc)`, by both ways of reading | `missing` | an error that names `x[]`, `coalesce`, `skipmissing` |
| `t.conc[1] + 1` | 1.5 | the same error |
| a schema with `Union{Missing,Float64}` | read | refused; the message names `Option{T}` |

- **Better:** `r.conc == 0.5` is a `Bool` for each row, where it was `missing` for one.
- **Worse:** a row of a table that states no schema is a `NamedTuple`, and shows `conc = Option{Float64}(missing)`. A row by a schema shows `Visit("high", 2, missing)`, as before. A struct converts what it is given, so its text can be pasted back; a `NamedTuple` does not.

## The demonstration (`probe/demo.sh`; `logs/demo.log`)

`sch/sessions/target.jl` with one word changed, 5 runs by turns. The sum of the medians: 50.03 s before, 49.84 now; 267 and 266 instances. The binary: 10.32 MB and 10.37. On six files its text, exit code and both PNG files are the same, byte for byte.

## Speed on a table (`probe/tables.sh`; `logs/tables.log`; 10^7 rows, one cell in ten missing, ms)

| | before | now |
|---|---|---|
| `describe` | 2,350 (288 MB) | **92** (none) |
| `floats(…; skipmissing = true)` | 29 | 24 |
| a loop by hand; `sum(skipmissing(…))` | 12.1; 10.9 | 10.9; 10.9 |
| reading 10^6 rows, to look; by a schema | 161; 164 | 174; 165 |
| `sortby(t, :conc)` | 1,790 | 1,840 |
| `dropmissing` | 67 | 79 |
| a filter by `coalesce.(conc .> 50, false)` | 29 | **40** |
| `count(ismissing, conc)` | 0.5 | **4.1** |

- **A cell takes 16 bytes, where the union's takes 9.** The slower rows copy or walk the column.
- **Sorting** goes by what the cells hold (E-1019's finding): `sort` of 10^6 cells 150 ms before that, 19 now, the union 15; `sortperm` 63 and 61 (`logs/sort.log`). Gate n379 compares the order with the union's.
- No loop of the packages carries an `Option` along: `describe` and `maximum(skipmissing(…))` carry the value.

## Programs and the check

- **Programs over a table stay known in full** (`probe/programs.jl`, `logs/programs.log`): `summary_text`, `describe`, `floats`, `rows`, `sortby`, `dropmissing`, each over a table without gaps, with gaps, and read by a schema: 21 of 21, as before. n79 and n264 hold it.
- **The packages' check** (`probe/passes.sh`, `logs/passes.log`): twelve modules, the same verdicts, times within a second. TableCore reads 6 calls from Julia's code, for 9 before. The other modules read the same calls; in `Uncertain` they are counted for more entries (160 rows for 101, one set).

## Found on the way

- **1150, repaired:** `@implement Base.Equatable S{T} where {T <: Base.Equatable}` overflowed the stack. One line in TraitWorld's `src/declared.jl`; gate n382.
- **1155, repaired:** a family that is in one set by its parameter's bound was a final non-member of no set, so `x isa Floatable` did not fold for any `Option`, and the net at TraitCSV's end refused TableCore's code. Now only the pattern of the asked set, or of a set within it, counts (`jl_membership_final`, `src/datatype.c`). Gate n383 asks again after each membership that changes the answer.
- **1156, not repaired:** two limits of the check at a value that is one of two open types. (a) A result annotated `::Column` is known by the two types inferred, not by the annotation; passed on to a `push!` or a wrapper it is refused ("a statement typed outside the engine's rules"). (b) `y isa Floatable` narrows neither of the two, so `Float64(y)` after it is refused. The way: a function of its own for the step (`addpresent!`, `number`), which sees one type at a time.
- **1157, a rule for ports:** a value known by its trait only, put into a `Vector{Column}`, makes every vector of the program a column of the table in a small build. My first form of `describe` did so, and 216 calls of a program were no longer known (n79).
- **A fault of mine, caught by n379:** `isequal(Option(NaN), NaN)` was `false` beside equal hashes.

## The oracles (`../oracle-runs/opt/summary.md`)

Against `own`'s: nothing new but one failure that did not repeat.

| | |
|---|---|
| corpus | 479 of 484, the five known |
| gates | 342 of 345: n75 and n130 known; **n271 once** |
| lib, mbuilds, sagc | pass |
| suites, base, scan, record | known items only; `record`, in a depot of its own, read 423,447 (`own` 423,940) |

**n271:** a run of its program ended well and left no trace file. It passed in the round before on the same julia and library, and three times of three after. Not explained.

## To run

`probe/j.sh` is Julia on the stage's trees, `probe/ref.sh` on those before; `P=` a project. `probe/mkproj.jl` makes the project with DataFrames, `probe/mkref.jl` the one before the stage. `plaincode.log`, `df.log` and `sort.log` were made before the last change of TraitTables, which they do not load.
