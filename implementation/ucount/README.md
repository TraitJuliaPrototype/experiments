# ucount (E-1028): what "a named type variable is one type" would refuse upstream and in scripts

A count, for the user's decision on option C (`writeup/plans/2026-12-26-unions.md`, §8). Nothing is built. No package is ported.

- **Julia** v1.13.2 (`R/julia-vanilla`), packages as upstream: DataFrames 1.8.3, CSV 1.3.0, StatsBase 0.34.14, CairoMakie 0.15.17, OrdinaryDiffEq 7.8.1 (`Manifest.toml`, `Manifest-ode.toml`).
- **Walk** (`walk.jl`): every method with a named `where` variable, its instances at a dispatch tuple that have inferred code. Once after the `using` lines (`load`), once after the work; `work` is what is new.
- **Mode `nowl`:** every package's PrecompileTools workload is switched off (`nowl.jl`), so an image holds no instance of a workload that nobody ran. The tables use it for (a) to (d). (e) uses `nocache` (`--compiled-modules=no`): `nowl` failed there on a lazy artifact that a node cannot download.
- **A method** is a source line. **At a union:** a named variable is bound to a `Union` type. `option`: `Missing` or `Nothing` beside one type. `Any`, abstract types and `UnionAll`s are counted apart; C as written does not refuse them.

## Upstream packages: methods made by the workload

Denominator: methods of packages (not Base, Core, a standard library) with a named variable that the work made an instance of. Statistics and DelimitedFiles count as packages here.

| Workload | at a union / all | instances | option | other union | `Any` | abstract | `UnionAll` |
|---|---|---|---|---|---|---|---|
| (a) script, Base and stdlib only | 0 / 9 | 0 / 10 | 0 | 0 | 0 | 0 | 0 |
| (b) the same with DataFrames, CSV | 13 / 101 | 17 / 189 | 13 | 1 | 0 | 0 | 0 |
| (c) StatsBase, Statistics | 6 / 37 | 8 / 73 | 6 | 0 | 1 | 0 | 0 |
| (d) a Makie figure | 2 / 328 | 5 / 1962 | 0 | 2 | 2 | 14 | 43 |
| (e) an ODE | 0 / 334 | 0 / 1453 | 0 | 0 | 0 | 0 | 2 |

The columns after "instances" count methods; one method can be in two.

**Base and stdlib, apart.** They are plain code, which C does not touch: (a) 54 / 144, (b) 66 / 266, (c) 70 / 234, (d) 56 / 319, (e) 1 / 290. `push!`, `setindex!`, `Vector{T}` and `Dict` at unions are among them.

**Present after `using`** (`load`, kept apart): packages have 1 or 2 methods at a union there in (d), none elsewhere. All tables and modes: `logs/table.md`.

## What was read

**Packages: all** methods at a union over all runs, 22 names on 20 lines (`logs/sample_pkg.txt`).

| Does the method need one type? | Names | Which |
|---|---|---|
| the variable stands at two places | 2 | `PooledArray` (`Dict{T,R}` and `Vector{T}`), two constructors |
| the body makes or reads a type of it | 17 | `StringVector{T}` and its `copy`, `Array{T,N}`, `similar_missing`, `groupreduce_init`, `copyto_widen!`, `rle` (`T[]`), `disallowmissing`, `summarystats`, `Observable{T}`, `observable_type`, `_addcounts!`, `radixsort_safe` |
| only named: `<:Any` would do | 3 | `hashrows_col!`, `StringVector`'s `getindex`, `addcounts_dict!` |

**Not Option's:** 3 of the 20 lines (`logs/nonoption.txt`): `DataAPI.defaultarray` at `Union{Missing,Nothing,String}`; Makie's `observable_type` and `Observable{T}` at unions of attribute types (`Union{Inside,Outside,Mixed}` and others). In Makie's case `T` is itself the type that holds the union.

**Base and stdlib: 40 drawn** from 92 names (seed 1; drawn before the `nowl` runs and (d)'s last; `logs/sample_std.txt`): 9 stand at two places, 26 make or read a type, 5 only name it. 5 of the 40 have a union that is not Option's.

The sorting is the builder's reading of each method's first lines.

## Answer

- A script of plain code meets no refusal: (a) ran no package method at a union, and C leaves Base and `Main` alone.
- Upstream packages, as written, bind a union at 20 source lines in these five workloads, at most 13 % of the package methods that ran (DataFrames and CSV); 17 of the 20 lines hold only `Missing` or `Nothing` beside one type.
- **Most need a type, not "any"** (19 of 22 names), so a port cannot just write `<:Any`: it writes `Option{T}`, or a second method. Option takes a column over only if its elements are `Option{T}`; a script's `[1, missing, 3]` or a CSV column is `Union{Missing,Int64}`.

## What the count does not model

- No package is ported. A port may write its signatures otherwise, or stay plain.
- `Main`'s own functions are not bound.
- A variable without a name (`v::AbstractVector`) is not counted. It is the more common way to take such a column.
- An instance is "inferred", which is not "ran": dead branches are inferred too, and a method the compiler skipped is missing.
- A call that reused an instance present after `using` is not in `work`.
- Five small workloads. No test suite was run (f).

## To run

Environments in `/p/tmp/$USER/tw/ucount/env` and `env-ode` from the `Manifest*.toml` here, `nowl.jl <scratch>`, then through `R/tools-local/onnode.sh`: `run.sh <cache|nocache|nowl> a_script b_dataframes c_stats d_makie e_ode`. Rows go to the scratch `rows/`; `table.py`, `sample.py`, `nonoption.py` read them.

## Memberships (added by the main session at the merge)

The count leaves one cost of C out. In the model (`formal/Formal/Program.lean`) C binds a *membership's* variable to one type too: `C := { oneType := .named, memberOneType := .named }`. The library states Base's containers as families: `Indexable{T} AbstractVector{T}`, `Keyed{K,V} AbstractDict{K,V}`, `Reiterable{T} AbstractArray{T}` and `AbstractSet{T}`, `MutableIndexable{T}` and `Resizable{T} Vector{T}`.

Today (`memberships/fam.jl`, `fam.log`; julia ad32c3a416, TraitWorld eee5c84) `Vector{Union{Missing,Float64}}` is in `Iterable` and `Indexable`, `Dict{Int,Union{Missing,Float64}}` in `Iterable` and `Keyed`, and checked code loops over the vector as `xs::Iterable`. Under C as modelled none of these would be a member. Without that part the model has a counterexample again (`Options.lean`, the `#guard` with `memberOneType := .nobody`; finding 1181).
