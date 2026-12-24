# E-972, stage sch: the schema of a file is a type

The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §1. The evidence it answers: [`../ux1/README.md`](../ux1/README.md) (E-971), its groups A, B, H and 744 of G. The changes are in the ports only: TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, branches `sch`.

**Build:** julia `next` 62d9fc68ef (`wt/ops-julia2`), TraitWorld `unified` 2c0ffdd. The base of the ports: TraitCSV 094dcb2, TraitTables e1ec1f4, TraitMakie 1888698, TraitDifferentialEquations 21797a5.

## 1. The criterion, written before the first change

The session `sessions/target.jl` is ux1's final session as I want it to read. It was written before any code. What the stage must show:

1. **It runs** in a real prompt, and `make_executable` builds it the first time, with 0 errors.
2. **The same output:** the text and both PNG files are byte-equal between session and binary, on ux1's `visit1.csv`, `visit2.csv` and `full.csv`.
3. **Right files are accepted:** `full.csv`, in which no cell is missing.
4. **Wrong files:** one line for each (`wrong.csv`, `wrongtype.csv`, `none.csv`) once caught, and exit 1.
5. **No line that is there only for the check or the build,** but the ones other groups cause: `nothing` at the end of the right-hand side (E), the handler in `main` (C).
6. **Each step after the first within 1 s.**
7. **A second schema compiles accessors only:** no function of the reader's or the table's loops is compiled again. The count is stated.
8. **Nothing lost:** the four ports' suites, TraitReport's `scripts/check.sh`, and the four demonstrators' builds (oracle `mbuilds`) as before.

## 2. The result

**Every point of the criterion is met.** The runs of this table and of the seconds are at the ports' heads TraitCSV 46fa247, TraitTables 698cdcd, TraitMakie 7c6fdce, TraitDifferentialEquations 6dd0ccd (branches `sch`), in session settings as a user has them, on shared compute nodes under load.

| # | Point | Outcome | Log |
|---|---|---|---|
| 1 | runs, builds the first time | met, in each of 3 timed sessions and the traced one; 0 errors; a binary of 9.7 MB | `logs/target-1.log`, `target-{1,2,3,trace}.tsv` |
| 2 | byte-equal output | met: the text and both PNG files on `visit1`, `visit2`, `full` | `logs/same-output.log` |
| 3 | `full.csv` accepted | met | the same, and `target-1.log` |
| 4 | one line for each wrong file, exit 1 | met | `target-1.log` |
| 5 | no line only for the check | met: what is left is `nothing` after `@. du = …` (740) and the handler in `main` (737) | `sessions/target.jl` |
| 6 | each step after the first within 1 s | met: at most 0.51 s (the fits). `using` takes 1.08 s, the build 35 s | `target-{1,2,3}.tsv` |
| 7 | a second schema compiles accessors only | met: 10 instances, 146 ms in all, no loop | `logs/second.log`, gate n264 |
| 8 | nothing lost | met: suites 48, 40, 96 and 300 tests; TraitReport's check 3 of 3; `mbuilds` 4 of 4 with 0 errors and equal output; the gates that load the ports (n72, n74, n79, n103, n111) | `logs/suite-*.log`, `report.log`, `mbuilds.txt`, `gates-sch.log` |

**Seconds per input** (median of 3 fresh sessions, run side by side on one node; in brackets the methods compiled, from the traced session; ux1's column is its own measurement of its final session):

| Input | This stage | ux1 |
|---|---|---|
| `using` | 1.08 (16) | 1.69 (16) |
| the file, to look; its schema; the struct; the file again | 0.12, 0.09, 0.04, 0.09 | |
| `describe`; `dropmissing`; the histogram; save | 0.19, 0.10, 0.06, 0.08 | |
| the fits | 0.51 (21) | |
| solve | 0.17 (7) | 0.74 (24) |
| data and model | 0.14 (3) | |
| solve again, with another right-hand side | 0.16 (4) | 0.16 (4) |
| the workflow as one function | 0.21 (17) | |
| the binary | 35.1 | |
| the binary on the second file | 0.27 | |

**What a plain `show` does to the solve** (one timed and one traced session each, some commits before those heads, with the same `show`, `logs/solve-*.tsv`):

| The first solve | Seconds | Compiled |
|---|---|---|
| `sol = simulate(fits);`, nothing shown | 0.11 | 3 |
| shown by this stage's `show` | 0.20 | 7 |
| nothing shown, then shown as Julia shows any struct | 0.11 + 0.57 | 3 + 8 |

So the default printing of a solution was about 0.57 s of the 0.74 s. The four methods the short `show` still compiles are the prompt's own, per result type (745).

## 3. What a user writes

`sessions/target.jl` is the session. The typed path in it:

```julia
t = TraitCSV.read("visit1.csv")        # to look
schema(t)                              # prints the struct
struct Visit
    group::String
    hour::Int
    conc::Union{Missing, Float64}
end
t = TraitCSV.read("visit1.csv", Visit)
d = dropmissing(t, :conc)              # d.conc is a Vector{Float64}
fits = [fitdecay(d[d.group .== g, :]) for g in unique(d.group)]
```

ux1 needed three helper functions here (`column`, `columns`, `samples`), a list of candidate types in the program and `floats(…; skipmissing = true)`.

## 4. The points of the design

**Where the schema is: a type parameter, `Table{S}`, over the same erased columns.**
- `S` is the struct. The table holds `names::Vector{String}` and `cols::Vector{Column}` as before, and no loop of the reader or the table sees `S`. Only the accessors do: they are what a schema compiles.
- `Table{Any}` states no schema, and is what `TraitCSV.read(path)` gives. One type of table serves both uses.
- *Rejected:* a struct of vectors generated per schema, which compiles every loop per schema; and a check at each access (`column(t, :conc, Float64)`), which is what ux1's user wrote.
- *Rust* has the same split: `derive(Deserialize)` writes code per struct, over a reader that knows none; the [csv tutorial](https://docs.rs/csv/latest/csv/tutorial/index.html) maps "your struct's field names to the header names in the CSV data". *Swift* has the compiler write [`init(from:)`](https://github.com/swiftlang/swift/blob/main/stdlib/public/core/Codable.swift) for a `Decodable` type. *Mojo* reads a struct's fields at compile time, [`reflect[T]`](https://mojolang.org/docs/manual/metaprogramming/reflection). Here one `@generated` function lists the fields, and needs no annotation on the struct.

**`schema(t)` prints the struct to paste.**
- It is the step from looking to a program. It shows the types of the cells there are, and its docstring says to widen a field that may be empty in another file.
- A name that is no Julia identifier is written `var"conc (mg/L)"`, and read back as the same column. Julia's parser writes some characters another way (`µ` as `μ`), so names are also compared as the parser writes them.

**A cell may be empty only where the schema says so.** As with `Option<T>` in Rust's csv ("either corresponds to an empty field or an integer"). An empty cell of a `String` field is the empty string.

**`dropmissing`, `select` and rows are rules on the schema.**
- `dropmissing(t, :conc)` gives a table whose `conc` is a `Vector{Float64}`: the type changes with the filter, as with Swift's [`compactMap`](https://github.com/swiftlang/swift/blob/main/stdlib/public/core/SequenceAlgorithms.swift), from `ElementOfResult?` to `[ElementOfResult]`. The new schema is a `NamedTuple` type; where nothing changes it stays `Visit`.
- `t[mask, :]`, `t[rows, :]`, `sortby` and `head` keep the schema. A mask with missing values is refused with the two repairs named.
- The rules are functions from types to types that the compiler evaluates (`TraitTables.Schemas`), so they hold where the names are written in the code. They are in a plain module. In a trait module, `push!` of a computed type is a run-time site, and no asserted effect applies over one (compiler §1.3, facts §8); the assertion is then dropped without a word (finding 751).

**`t[i]` and iteration give the schema's own values,** a `Visit`; after `dropmissing`, a `NamedTuple`.

**Errors are one line with concrete fields.** `CSVError` holds `file`, `line`, `column`, `cell`, `msg`: strings and a number, so a build can print it. Rust's csv names record, line, byte and the field's index ("record 42 (line: 43, byte: 1710): field 2: invalid digit found in string"); here the line is the editor's, the column has its name, and the cell is shown:
```
wrong.csv: no column conc; the columns are group, hour, concentration
wrongtype.csv, line 2, column hour: "9h" is no Int
CSV text, line 3, column hour: the cell is empty, and Visit allows no missing cell here (hour::Union{Missing, Int} does)
```

**A field type of another package joins by one membership:** `@implement CSVCell Dose`, beside its `tryparse`. `Dose` and `Union{Missing, Dose}` are then fields, by two families over `T <: CSVCell`. `CSVCell` is Rust's `FromStr` with an opt-in. Without the membership the read says what to declare. A user's program cannot declare `Vector{Dose}` a `CSVColumn` itself, since it owns neither; the cell trait is what makes this possible.

**In the build** the struct fixes every column's type, so `Bool` or a user's cell type costs its column's code and nothing is guessed. The candidates given as a list (`types = [...]`) stay untyped for a build: with a schema they are not needed.

**The solution, the plots.**
- `sol[i, :]`, `sol[i, k]`, `sol[:, k]` and `length(sol)` as SciML has them. `component`, which computes `sol[i, :]`, is written at the trait `Trajectory`, so it serves every solver.
- `saveat = 1.0` is SciML's: it [expands to `tspan[1]:saveat:tspan[2]`](https://docs.sciml.ai/DiffEqDocs/stable/basics/common_solver_opts/) and saves the end.
- `label =` for lines and scatters, and `axislegend(ax; position = :rt)`. A recipe says how it is listed by two operations of the trait `Plot` that have defaults, so a user's recipe needs no change.
- Colours cycle per plotting function, as in Makie (its `compute-plots.jl` compares `plotfunc` of the axis's plots): a group's points and its line share a colour.

## 5. Rule choices that change what users see

- A program states its schema as a struct; `read(path)` without one is for looking, and its docstring says so.
- A column of the file that no field names is not read, and is no error. A field without a column is one.
- `t["conc"]` is a column of a type not known: a string is a name found at run time. `t.conc` and `t[:conc]` are typed.
- A table with a schema takes no new column.
- An axis shows its plots as they are kept, in their box: `Dynamic{Plot}(Hist(3 values in 5 bins))`.

## 6. Findings

| ID | Finding | Case |
|---|---|---|
| 750 | **A call that found no method stays so after a membership that reaches it through a family's bound.** With a trait with a parameter, `Col{T}`, and a family `Vector{T} where {T <: Cell}`, storing a `Vector{Dose}` in a `Vector{Col}` raises, `@implement Cell Dose` follows, and the same call still raises `MethodError`, while `isa`, `<:` and `hasmethod` say it is a member. A trait without a parameter is right. It breaks a trait guarantee, that a membership is seen by every later call. In TraitCSV's own order (a refused read, then the membership, then the read) the read works. *Proposal:* the edge that a call without a method leaves is ended by a membership at the family's bound too, as `isa`'s is. | `probes/late-cell3.jl`, `logs/late-cell3-{a,b,c}.log`; the right ones: `late-cell.jl`, `late-cell2.jl`; `probes/open.jl` |
| 751 | **A `:foldable` function in a trait module can lose its assertion without a word.** The rule is right (facts §8); the author sees only an `Any` far away: `dropmissing`'s result was untyped, and found by a test alone. *Proposal:* the package check, or a warning at the definition, names an `@assume_effects` that a run-time site switches off, and the site. | `probes/fold3.jl`, `probes/fold5.jl`, `logs/fold3-b.log`, `logs/fold5.log` |
| 752 | **A wrong column name passes the check.** `t.dose` on a `Table{Visit}` is "fully typed" and raises in every run; Rust refuses `row.dose`. The type is known to hold no such field, so the call can only raise. Finding 589's class, now on the path every user takes. *Proposal:* in the program's own code, a call that can only raise is refused, or at least reported, with its message. | `probes/open.jl`, `logs/open.log` |
| 753 | **The package check raises on a type test of a union that holds no stand-in:** `minimum` of an empty set in `_builtin_test` (`TraitWorld/src/standin.jl:1550`), at `x isa ColorSpec` with `x::Union{Symbol, ColorName}` in TraitMakie's constructors. The whole module gets no answer. *Proposal:* no stand-in in the type means the test depends on no variable. For stage chk3. | `probes/pkgcheck.jl` (which goes on past it and prints the place), `logs/pkgcheck-sch.log` |
| 754 | **The package check refuses an operation at a type variable:** `tryparse(T, cell)` with `T <: CSVCell` is checked at `T = Dynamic{CSVCell}`, the box, which has no `tryparse`: "no method", though the trait declares the operation. This is Rust's `T::from_str` in `fn f<T: FromStr>`, the plainest generic code there is. *Proposal:* a variable bounded by a trait stands for a member in a type's place too. For stage chk3. | the same, `CSVCore` |
| 755 | The package check calls `Table{Any}` "an abstract type that is no trait" and so proposes no result type. It is concrete. | `probes/any-parameter.jl`, `logs/any-parameter.log` |
| 756 | **A result computed from the schema cannot be written in a signature.** `select` and `dropmissing` return `Table{present(S, names)}`; rule 5 asks for a declared result, and rule 14 for one in terms of `S`. *Proposal:* a declared result may call a `:foldable` function of the type variables. A question for the design, not repaired here. | `logs/pkgcheck-sch.log`, `TableCore` |
| 757 | A doubled quote in a quoted cell stays doubled: `"say ""hi"""` reads as `say ""hi""`. Older than this stage; the reader keeps a cell as a range of the text. | `probes/open.jl` |

**The package check of the ports' trait modules** (their mode is off; `check_fully_typed(M; own = true)`), at the ports' base and now:

| Module | Surface faults | Entries not fully typed at their check signature |
|---|---|---|
| TableCore | 16, now 3 | 3 of 21, now 9 of 27: rule 14 at the schema's parameter |
| CSVCore | 2, now 1 | 0 of 14, now 2 of 19: finding 754 |
| PlotCore | 20, now 22 | 6 of 87, now 8 of 106 |
| TraitArrayTools | 4, now 5 | 5 of 7, now 7 of 12 |
| ODECore | 52, now 52 | 58 of 128, now 59 of 136 |

## 7. At the merge

- The library's exception 301 in `tools/oracles/known.txt` (the φ-type scan at `readtable`, `CSVCore.jl:131`) matches nothing with these ports: the scan finds 0 sites in `table` and `report` (`logs/scan.counts`). The other known sites are as listed.
- Code outside the ports that read `t.cols` or `t.names` uses `TableCore.columnsof(t)` and `namesof(t)`: a table's properties are its columns. None was found in the gates, the tools or TraitReport.
- A caller of `CSVCore.readtable` passes a file name as a fourth argument.

**Run by the main session on the merged heads** (julia 62d9fc68ef, TraitWorld 76fc0f6, experiments 1403a43b): the gates 255 of 257, the two known ones failing (n75, n130); `mbuilds` 4 of 4 with 0 errors and equal output; the four ports' suites; TraitReport's check 3 of 3 (`../oracle-runs/schm/`, `logs/suite-*.log`, `logs/report.log`). The exception 301 is taken out of `known.txt`.

## 8. How to run

From the workspace root; each script says at its top what it writes.

```sh
N="tools-local/onnode.sh -c 8 --"; S=wt/sch-exp/implementation/sch
$N $S/images.sh                        # the package images
$S/times.sh; $N $S/same-output.sh      # the session 3 times and traced; then session against binary
$N $S/suite.sh TraitCSV TraitTables TraitMakie TraitDifferentialEquations
$N $S/checks.sh report; $N $S/checks.sh mbuilds; $N $S/gates-ports.sh sch
tools-local/onnode.sh -c 4 -- wt/sch-root/experiments/implementation/sch/gate.sh      # n264
$S/n.sh probes/typed.jl                # a probe, to logs/typed.log
```

- `wt/sch-root` is a root of links with this stage's worktrees of the ports in it, since the projects name them by relative paths.
- `prompt.py` is ux1's: it types a session into a real prompt.

## 9. Limits

- One machine, one build, three sessions; the three ran at the same time on one node. ux1's column was measured by that stage, at another load.
- The binary is run beside its Julia (finding 741).
- The control without traits (`PlainTables`, `PlainPlots`) has no schema, labels or legend, so nothing here compares against it but TraitReport's check, which uses none of them.
- `CSVError`'s and `SystemError`'s texts reach the user through the handler in `main`; what an uncaught one prints is 737's.
