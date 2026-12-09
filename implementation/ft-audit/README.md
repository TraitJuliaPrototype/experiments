# FT-0: the audit of fully typed packages (W-192)

Stage FT-0 of [the implementation plan for fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
(its §4 FT-0, §5.5, §7 X-1 and X-2) for [the design](../../../writeup/plans/2026-12-09-fully-typed-packages.md) (its §6).
It replaces the review's static count (`../aot-review/audit_static.jl`, a lower bound by spelling). The tool changes no
code of Julia or the library: it defines the opaque stand-in itself and reads the library's check.

## What it reports

**X-1, per package** (`audit.jl`, the module `ftaudit.jl`): a row per method in `logs/audit-<label>.tsv`, the summary in
`logs/audit-<label>.txt`. The methods are every method defined in the package's modules, classed as:
- **public:** its function (or a constructor's type) is the package's own and exported or `public` by one of its modules;
- **foreign:** a method of another package's function (`Base.show(::IO, ::Table)`);
- **internal:** the rest;
- set apart: the library's machinery (methods `@trait` and `@implement` define: an operation's forwarders at
  `Dynamic{<:X}` and `Compiled{<:X}`, `implements`), and Julia's untyped default constructor (`T(a, b)`, which calls
  `convert`), which the struct's definition does not declare.

The summary's items:
1. **Public methods with no declared signature.** Declared: by `@declare` (`declared_signatures(f)`), by a trait's contract
   (an operation), by a struct's definition (its typed default constructor), or implicitly (rule 5: a written result over
   a signature built from concrete types, traits and variables). Otherwise the reasons: the result not written, a
   signature not rule 6 (an argument or a variable's bound at an abstract type that is no trait, `Vector{Real}`).
2. **The variables neither bounded by a trait nor parametric.** Each method is checked at its check signature (below). A
   variable is *parametric* where no fault names its stand-in; the faults are the check's refusals, its "no method"
   statements, a test by methods (`hasmethod`, `applicable`), a generated function at an open value, and the faults of the
   branches a type test narrows (rule 7: in the branch where `x isa S` holds, `x` is a fresh opaque type under `S`; a
   concrete `S` is used as is). The line also counts the calls at an open value that reach a method at `Any` of a
   function that is none of an operation, a declared, an owner-only or the package's own (the boundary's reading of the
   plan's §3.4; `strict_fallbacks` in the table), and the type tests in Julia's code that the check reaches at a
   stand-in (counted, not narrowed).
3. **Surface results neither concrete (rule 6, parameters at every depth) nor declared:** the result inferred at the
   check signature; stand-ins count as the method's variables, boxes and traits count.
4. **The methods the package's own tests never run** (`cov.sh`, `covapply.jl`): the tests under `--code-coverage` of the
   package's sources into an LCOV tracefile; a method ran where a line of its body (from its line to the next method's in
   the file) has a count. Not compiled is "never ran" too.
5. **Per surface method, the verdict of `fully_typed`** at the check signature, closed and in a session; the "no method"
   statements (`Core.throw_methoderror` where no method applies at the types known, the plan's §10 helper) in the code the
   closed check compiled; where the faults sit (the package's code, Base, the standard libraries, other packages).
6. **The plan's §8.4:** the surface methods not declared yet that could be declared as they stand (a rule 6 signature,
   every open variable bounded or parametric), and of the others: a signature not rule 6; a fault that is numeric (`+`,
   `<`, `zero`, `Float64` at the open type); faults only in Base's code.

**The check signature** (`check_signature`): the box `Dynamic{X}` at an argument at a trait; at each open variable an
opaque stand-in `Opaque{N}`, `mutable struct Opaque{N} end`, one `N` per variable (mutable: a singleton folds `===`, the
plan's §3.2). Open variables are a `where` variable with no bound, an untyped argument, a family's parameter written bare
(`Vector`), and a trait's parameter left open (`c::Column`). A variable or an argument bounded by an abstract type that
is no trait (`T <: Real`, `x::AbstractString`) stands as a fresh `mutable struct OpaqueUnder_… <: S`, which has `S`'s
generic methods only. `IO`, a type with a contract, stands as `IOBuffer`. A vararg is one value.

**The stand-in members.** The closed check counts a set's members by use: a box at `Column{Opaque{2}}`, or a place typed
`Column` (`Table.cols::Vector{Column}`), has no member at a cell type the package never saw, and the code after a call
there is dead (the design's rule 16, not built). So the entry the check reads first stores a member at the stand-in at
those places: the trait's family member with the stand-in as its parameter (`Vector{Opaque{2}}` at `Column{Opaque{2}}`;
`Vector{Opaque{1011}}` at `Column`, one per trait with an open parameter in the session, the stand-ins 1001 on). A trait
with no family member (`Callable`, `IntegratorView`) cannot get one: such a box is listed as vacuous, its closed verdict
says nothing until rule 16 is built, and only the walk (plain inference, where an operation's call has its declared
result) reads the code after the call.

**X-2** (`declcount.jl`): every method of a session that falls under a proposed declared signature of Base's (the plan's
§5.2; the design's rule 22 with `==` and `length` both ways: `Bool` and `Union{Bool, Missing}` for `BoolLike`, `Int` and
`Integer` for `L <: IntegerLike`) is inferred where both apply, as the definition hook's rule 10 reads it
(`TraitWorld._infer_new_method` at the intersection), and classed within, wider, disjoint, or only throws; per function
and owner group (Base, the standard libraries, TraitWorld, the ports, other packages), with the disjoint and wider by
owner. Two sessions: the forks' environment (`forks/env_forks`) and the demonstrators' (`../w134/env_demo`), each with
every standard library that loads.

## How to run

On a compute node (`tools-local/onnode.sh`, QoS standby), from the workspace root, after `source env.sh`. The scripts
use julia `wt/ft3-julia` (FT-3's tree, the code of `next` 15699b8f62, built) unless `JULIA` is set, the library's main
tree (`TraitWorld`, branch `unified`), and the depot `wt/ftaudit-depot` stacked on the workspace's.

| Script | What |
|---|---|
| `run_cov.sh [labels…]` | item 4: each package's tests under coverage (`cov.sh`): `logs/cov-<label>.info`, `.log` |
| `run_audits.sh <tag> [labels…]` | X-1: the audit of each package: `logs/audit-<label>-<tag>.{tsv,txt,log}`; item 4 appended where the tracefile is there (`covapply.jl`) |
| `run_decl.sh <tag>` | X-2: `logs/decl-{forks,demo}-<tag>.{txt,tsv,log}` |
| `gate.jl logs/audit-tables-<tag>.tsv` | FT-0's gate |

The labels: `tables` (TraitTables), `csv` (TraitCSV), `plotcore` (TraitMakie's `PlotCore`), `odecore` (ODECore of
TraitDifferentialEquations), `columncore` (the forks' `Tables.ColumnCore`), `forkcsv` (the forks' CSV), `dataframes`
(the forks' DataFrames). The tests under coverage: TraitTables', TraitCSV's and TraitMakie's suites,
TraitDifferentialEquations' suite for ODECore, the forks' Tables suite for `ColumnCore`, CSV's suite; DataFrames' suite
is not run (about 17 minutes of tests on the build without coverage, `forks/logs/DataFrames-M6.log`: not minutes).

## Limits

- **Today's check, program mode.** The closed check is today's (`fully_typed`): a set's members are final. Package mode
  (the plan's §3.1) and rule 16 are not built; the stand-in members stand in for the second.
- **The walk** is plain inference, unoptimized, at the check signature, following the package's own callees and every
  callee with a stand-in among its argument types, up to 250 instances per method.
- **Attribution.** A refusal names a variable where its statement shows the stand-in, or where an instance between it
  and the checked method holds one variable's stand-in only. Others count for the method, not for a variable.
- **Narrowing** is followed one level, in the package's own code, for a test whose subject is the stand-in itself;
  tests in Julia's code at a stand-in are counted, not followed.
- **Item 4's ranges** run from a method's line to the next audited method's in the file.
- **X-2's "wider"** is an upper bound of the methods that break a declaration: a method at an abstract signature often
  infers `Any` and is right at every concrete type (the plan's §3.3).

## Results

The gate, and X-1 and X-2: below, dated. Each number is a count on the build named; for the evidence a number needs its
registry row.

### 2026-12-09: the gate, X-1 (`r2`), X-2 (`r1`)

Build: julia `wt/ft3-julia` 15699b8f62 (the code of `next`, FT-3's declared signatures; not FT-1), TraitWorld `unified`
1cf9f47 (as loaded at each audit's start: `audit-dataframes-r2.txt`'s header names 7ab1a4b, the head when the run
ended, 17:07; DataFrames was loaded at 16:57, before FT-1's merge at 17:02), TraitTables e1ec1f4, TraitCSV 094dcb2,
TraitMakie 1888698, TraitDifferentialEquations 21a5aa5, the forks at their `unified` heads; product setting, strict
mode off; compute nodes csp14c03 and csp14c04 at load 20 to 60; one run each. Counts, no timings.

**The gate** (`logs/gate-r2.log`): **PASS.** TraitTables has nine methods at `Column` with the cell type open
(`addcolumn!`, `take`, `sortperm_col`, both `floats`, `numsummary`, `othersummary` with `where {E}`, `summarize`,
`cellstring`); `show(io, MIME"text/plain", t)` has two refusals, `string(::Opaque{1011})` and
`String(string(…))`, both in `cellstring`, at the stand-in member of `Table.cols::Vector{Column}`.

**X-1** (`logs/audit-<label>-r2.txt`; item 4 from `logs/cov-<label>.info`):

| Package | Methods (public, foreign, internal) | 1. public, no declared signature (signature not rule 6) | 2. open variables neither bounded nor parametric | 3. surface results neither concrete nor declared | 4. never run by the tests: all, surface | 5. surface checked: closed, session, with a "no method" | 6. undeclared surface declarable as it stands |
|---|---|---|---|---|---|---|---|
| TraitTables | 37 (25, 6, 6) | 21 of 25 (1) | 11 of 18 | 0 of 31 | 5 of 37, 5 of 31 | 29, 5, 8 of 31 | 19 of 27 |
| TraitCSV | 17 (13, 0, 4) | 2 of 13 (0) | 2 of 4 | 0 of 13 | 0 of 17, 0 of 13 | 13, 0, 0 of 13 | 2 of 2 |
| PlotCore | 123 (87, 0, 36) | 20 of 87 (0) | 3 of 15 | 10 of 87 | 21 of 123, 18 of 87 | 84, 54, 2 of 84 | 19 of 20 |
| ODECore | 322 (115, 26, 181) | 52 of 115 (11) | 94 of 921 | 7 of 141 | 51 of 322, 21 of 141 | 131, 92, 32 of 133 | 28 of 57 |
| `Tables.ColumnCore` | 15 (11, 0, 4) | 3 of 11 (0) | 4 of 36 | 0 of 11 | 10 of 15, 7 of 11 | 8, 6, 3 of 8 | 3 of 3 |
| CSV (fork) | 980 (87, 145, 748) | 16 of 87 (1) | 289 of 994 | 14 of 232 | 175 of 980, 104 of 232 | 202, 26, 30 of 219 | 114 of 145 |
| DataFrames (fork) | 1,524 (148, 801, 575) | 136 of 148 (94) | 1,040 of 3,368 | 62 of 949 | not run | 758, 611, 597 of 905 | 180 of 886 |

- The library's machinery set apart: 8, 13, 66, 145, 32, 68, 16 methods. Julia's untyped default constructors apart:
  2, 0, 14, 4, 0, 5, 1.
- Declared today: by a trait's contract 2, 10, 53, 43, 8, 64, 0; by a struct's definition 2, 0, 14, 19, 0, 5, 2;
  implicitly 0, 1, 0, 1, 0, 2, 10; by `@declare` 0 everywhere (no port declares yet).
- Item 6's "needing a bound": TraitTables 8 (numeric 3), ODECore 29 (a signature not rule 6 11, numeric 2), CSV 31
  (8, 0), DataFrames 706 (500, 39). Over all methods, the methods with a numeric fault at an open variable:
  TraitTables 6, ODECore 19, DataFrames 21.
- Where the checks' faults sit (refusals and "no method" by the module whose code holds them): TraitTables Base 9, the
  package 10; ODECore the package 52, Base 28; CSV the package 1,959, Printf 1,950, Base 1,672; DataFrames Base 17,615,
  the package 15,636. The forks' counts are inflated: their methods at abstract argument types are checked at a fresh
  type under each, and Base's generic code at such a type refuses many calls.
- Boxes with no member at the stand-in (the trait has no family member; vacuous closed verdict until rule 16): TraitCSV
  2, ODECore 57 (`Callable`, `StepView`, `IntegratorView`, …), `ColumnCore` 3, CSV 1.
- DataFrames 24 and CSV 1 methods fell out of the table by an error of the signature builder (a `Union` with a
  component it could not form, a `Type` with a variable in a `Vararg` count; `audit-*-r2.log`); the builder now lists
  such a method as "no check signature".
- Findings the tool makes in passing: TraitTables' `show(io::IO, t::Table)` can only throw (`size(t, 1)` has no
  method; its tests never run it); ODECore reaches the library's generated function `_declared_fields` at an open
  value in 16 methods (rule 7 refuses a generated function at an open value).

**X-2** (`logs/decl-forks-r1.txt`, `logs/decl-demo-r1.txt`): methods within, wider, disjoint, only throwing; the forks'
session, with 62 standard libraries, then the demonstrators' session's other packages.

| Proposed declaration | Methods (forks; demo) | Base: within, wider, disjoint | Standard libraries | Disjoint elsewhere |
|---|---|---|---|---|
| `show(io::IO, x)::Nothing` | 277; 467 | 126, 11, 0 | 89, 5, 0 | DelaunayTriangulation 1 |
| `show(io::IO, ::MIME, x)::Nothing` | 124; 225 | 40, 12, 0 | 23, 17, 0 | Contour 5, DelaunayTriangulation 2, Cairo 1, ComputePipeline 1, Observables 1 |
| `print(io::IO, x)::Nothing` | 44; 43 | 24, 4, 0 | 10, 0, 0 | — |
| `showerror(io::IO, e::Exception)::Nothing` | 64; 92 | 35, 4, 0 | 9, 2, 0 | DelaunayTriangulation 3 |
| `string(x)::String` | 25; 24 | 16, 1, 0 | 6, 0, 0 | InlineStrings 1 (`string(::InlineString)`) |
| `hash(x, h::UInt)::UInt` | 101; 119 | 38, 17, 0 | 20, 8, 0 | — |
| `isequal(a, b)::Bool` | 51; 80 | 20, 0, 0 | 9, 0, 0 | — |
| `isless(a, b)::Bool` | 71; 84 | 17, 18, 0 | 5, 7, 0 | — |
| `==(a, b)::Bool` | 257; 356 | 78, 47, 5 | 31, 43, 0 | — |
| `==(a, b)` within `Union{Bool, Missing}` | 257; 356 | 90, 40, 0 | 39, 35, 0 | — |
| `length(x)::Int` | 170; 246 | 40, 34, 0 | 8, 9, 1 (LibGit2: `UInt64`) | TranscodingStreams 1, DelaunayTriangulation 1 |
| `length(x)` within `Integer` | 170; 246 | 43, 31, 0 | 11, 7, 0 | DelaunayTriangulation 1 |
| `ndims(x)::Int` | 29; 30 | 10, 4, 0 | 2, 0, 0 | — |
| `displaysize(io::IO)::Tuple{Int, Int}` | 6; 6 | 4, 0, 0 | 1, 0, 0 | — |
| `iterate(x)` | 223; 273 | 106, 15, 0 | 25, 3, 0 | — |
| `iterate(x, s)` | 254; 311 | 105, 16, 0 | 52, 4, 0 | — |

Base's five disjoint methods of `==` are `Missing`'s (`==(::Missing, ::Any)` and the like). Base's `string(s::AbstractString)`
is wider (`AbstractString`), not disjoint. The ports' own methods: TraitTables' `show(io::IO, ::Table)` only throws (above).

### 2026-12-09: with the library's stand-in (FT-2, `ft2{lib,tool}-r4`)

The tool takes the library's `TraitWorld.Opaque`, `opaque_under` and `_family_member` where the library has them
(`FT_LIB_STANDIN=0` keeps its own), and reads the check kept under FT-1's key. Run by `../ft2/controls.sh report r4` on
julia `ft2` 579db69f00, TraitWorld `ft2` 01be0c8, TraitTables and ODECore through `../ft2/env-*`; node csp14c01, load
about 42; one run each. The two stand-ins give the same items 1 to 6 on both packages but ODECore's "in a session" (5
against 68 of 133) and its boxes with no member (32 against 57): the library's `_family_member` reads the family
patterns, so two more stand-in members are planted. The differences from `r2` are the build's (FT-1's "no method"
kind): see `../ft2/README.md`.
