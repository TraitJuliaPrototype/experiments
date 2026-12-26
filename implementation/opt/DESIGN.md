# opt (E-1013), part 1: `Option{T}`, a value that may be missing, as one type

**Status:** a proposal; nothing is built. The user, 2026-12-26: "we should have an Option type that does not behave like a union here and use that for columns that contain missing values". The probes are `probe/`, their results `logs/`. Every choice is mine unless it says otherwise.

**In short:** the type fits the check. At known types the check knows it with no new rule, and a forgotten test is refused at its line. The user's text stays but for four kinds of lines (§3). Two costs: the type has to live in Julia's image (§1), and a plain package that asks "may this column miss a value?" by the element type gets a silent wrong answer (§5).

## 1. The type

```julia
struct Option{T}
    held::Union{Missing,T}      # private; a T that may itself be missing is refused
end
```

- **One field that is a small union, not a flag beside a value.** `Option{Float64}` takes 16 bytes either way. `Option{String}` takes 8 and lies in the array; with a flag it is a box of its own per cell, since its value may be undefined (`logs/memory-build.log`). Two empty ones are `===`. **It is not `isbits`,** against the brief: Julia calls no struct with a union field so. It is stored inline all the same.
- **It lives in Julia's image, `Base.Option`, and TraitWorld exports it.** Defined in a package, its methods of `ismissing`, `==`, `isequal` and `convert` end 1,031 compiled instances of our build when they load, 605 of them the compiler's own; 1,563 in v1.13.2 (`logs/invalid.log`). Gate n351 forbids that. TraitCSV must see the type too: it alone may declare `Vector{Option{T}}` a column it reads (tried from outside: refused as a pirate's). Rust, Swift and Mojo have it in the standard library. **So part 2 needs a Julia tree, which the brief does not give.**
- **Made** by writing the value or `missing` where the type is known: `Option{Float64}[0.5, missing]`, `Visit("low", 1, missing)`, `push!(v, 2.5)`. Else `Option(0.5)`, `Option{Float64}(missing)`. No new name for "none". Swift does so with `nil` and a plain value.
- **Taken out** by `x[]`, which raises where it is empty (Mojo's `opt[]`, Rust's `unwrap`, Swift's `x!`), or `coalesce(x, d)`, always a `T` (Rust's `unwrap_or`, Swift's `??`). `ismissing(x)` asks.
- **How the check knows after the test:** it need not. `x[]` is a `T` by its result, and its raise is on purpose. `s += x` without `[]` is refused at the line, after a test too (`logs/typed.log`: `Test`, `Forgot`, `ForgotTested`). The price: `x[]` without a test passes, as `unwrap` does in Rust.
- **Printed** `0.5` or `missing` in a column, a table and a string; alone or in a struct `Option(0.5)`, `Option{Float64}(missing)`. What an array prints can be pasted back.
- **Not to be confused with** `nothing` and `Some`: "no such thing" stays `Union{Nothing,T}`. `something(x)` gives the `Option` back.

## 2. Memberships

| | Choice | Rust | Swift | Mojo |
|---|---|---|---|---|
| `==`, `Equatable` where `T` is | always a `Bool`; two empty ones are equal; a plain value compares as if wrapped: `t.group .== "low"` is a mask | yes, but not with a plain value | yes, all of it | yes, but not with a plain value |
| `hash` | the value's own, so a `Dict` finds `Option("low")` under `"low"` | a member | a member | a member |
| `isless`, `Comparable` where `T` is | for sorting only, **empty last**, as `sortby` today | yes, empty first | none | none |
| `<`, `min`, `max` | **none.** Base's fall back to `isless` and would answer in silence, so they are taken back by a call without a method. The check refuses `x > 1.0` at its line | yes | removed ([SE-0121](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0121-remove-optional-comparison-operators.md): "surprising") | none |
| arithmetic | none | none (a sum of `Option`s is one) | none | none |
| `map(f, x)` | an `Option` of the result; its type at an empty one is inferred, as for an empty comprehension | yes | yes | yes |

Sources, all read: [`option.rs`](https://github.com/rust-lang/rust/blob/master/library/core/src/option.rs), [`Optional.swift`](https://github.com/swiftlang/swift/blob/main/stdlib/public/core/Optional.swift), [Mojo's `Optional`](https://docs.modular.com/mojo/std/collections/optional/Optional/).

- **For no arithmetic:** with it, `+` and `log` would pass an empty value on, and a user's own function with a typed argument would not. One rule holds for all: `map.(f, v)`. An empty value cannot get into a number unseen.
- **Against it, the strongest objection to the whole idea:** Julia had this type, `Nullable`, and dropped it for `missing` ([the reasons](https://julialang.org/blog/2018/06/missing/)). (a) Data need missing values that pass through a formula, programs need ones that must be handled, and one type cannot be both. (b) The type of an empty result needs inference. (c) The memory layout. (c) is small here (§6), (b) is left in `map` alone. (a) stands: `2 .* t.conc` becomes `map.(x -> 2x, t.conc)`. Plain code keeps `missing` for that.
- **`!=` counts an empty cell as different:** `t[t.group .!= "low", :]` keeps those rows, where today it raises. Swift does the same. I am least sure of this one.

## 3. A user's column

| Today | With `Option` | |
|---|---|---|
| `conc::Union{Missing, Float64}` | `conc::Option{Float64}` | shorter |
| `sum`, `mean`, `hist` of `skipmissing(t.conc)`; `count(ismissing, t.conc)`; `dropmissing(t, :conc)`; `sortby(t, :conc)`; `floats(…; skipmissing = true)`; `t[.!ismissing.(t.conc), :]` | the same | |
| `t[t.conc .> 1, :]` raises where a cell is missing, and names the way out | raises always, and names it | stricter: also for a file that happens to have no gap |
| `t[coalesce.(t.conc .> 1, false), :]` | `t[coalesce.(t.conc, 0) .> 1, :]` | **changed.** For `.< 1` the user must choose another number, or `dropmissing` first |
| `log.(t.conc)`, `2 .* t.conc` | `map.(log, t.conc)`, `map.(x -> 2x, t.conc)` | **longer** |
| `ismissing(r.conc) \|\| (s += r.conc)` | `ismissing(r.conc) \|\| (s += r.conc[])` | **longer by `[]`** |
| `Float64.(c[.!ismissing.(c)])` | `collect(skipmissing(c))` | **changed** |
| `t[2]` shows `Visit("high", 2, missing)` | `Visit("high", 2, Option{Float64}(missing))` | **stranger** |
| `sum(t.conc)` is `missing` | raises, and names `skipmissing` | |

- `skipmissing(v)` is Base's own iterator over a view of the column as a union, without a copy. So sums stay pairwise and `argmax` gives the column's index.
- Tried on today's ports (`logs/ports.log`): reading at a schema, showing, filtering, sorting and `schema(t)` work with no change once TraitCSV declares the column. `describe`, `numericnames`, `floats` and `dropmissing` need theirs. **Until then `dropmissing` keeps the empty rows in silence,** so all move in one step.

## 4. The schema

- `conc::Option{Float64}`; `@schema` and `schema(t)` write it; `TraitCSV.read(path)` gives such columns. An empty cell is an empty `Option`, as in Rust's [csv](https://docs.rs/csv/latest/csv/tutorial/index.html).
- **A field `Union{Missing,Float64}` is an error that names the other form.** Accepted as a spelling, `t.conc` and `t[1].conc` would have two different types for one field.
- `table("a" => v)` with a vector of `Union{Missing,T}` converts it, a copy. It is the door from plain code.

## 5. The border to plain code

- **Out:** `convert(Vector{Union{Missing,Float64}}, v)` or `coalesce.(v, missing)`; 18 ms for 10^7 cells. **In:** `convert(Vector{Option{Float64}}, v)`, 27 ms.
- **Handed over as it is** (`logs/plain.log`; upstream's packages on v1.13.2):
  - Statistics raises, and a hint on `MethodError` names `skipmissing`, `coalesce` and the conversion. CairoMakie raises with its own long text and no hint. TraitMakie gets a method that says it.
  - **Silent and wrong:** DataFrames' `dropmissing` keeps the empty row, and CSV writes the word `missing` in place of an empty cell. Both decide by the element type. No method of ours can reach that.
- So a table should cross by a Tables.jl extension that converts (`DataFrame(t)`); there is none today. A bare column must be converted by the user.

## 6. Memory and speed

10^7 cells, a tenth empty; ms, least of 5 (of 2 for reading, of 1 for sorting), one run on a loaded node (`logs/memory-build.log`; v1.13.2 is alike, `memory-plain.log`):

| | bytes a cell | read | sum by a loop | with `@simd` | `sum(skipmissing(v))` | `dropmissing`'s loops | `sortperm` |
|---|---|---|---|---|---|---|---|
| `Union{Missing,Float64}` | 9 | 604 | 12.2 | 2.1 | 10.8 | 51.8 | 1407 |
| `Option`, one union field | 16 | 644 | 10.9 | 4.2 | 10.8 | 44.2 | 2053 |
| `Option`, a flag and a value | 16 | 642 | 11.4 | 8.8 | — | 52.3 | — |
| values and flags apart | 9 | 610 | 12.5 | 2.3 | 13.3 | 44.3 | — |

**A plain `Vector{Option{T}}`, not two arrays.** Apart, it saves 7 bytes a number and gains only under `@simd`; it costs a column type of its own, and `t.conc` would be no `Vector`. Arrow keeps them apart ([validity bitmaps](https://arrow.apache.org/docs/format/Columnar.html)); a member of `Column` can do so later. Sorting is 1.5 times slower; sorting the view as a union should bring it back (not tried).

## 7. What it does not solve, and what would show it wrong

- **Generic code of a checked package** (`Vector{Option{T}}`, `T` open) cannot use `x[]`, `coalesce` or `push!` yet: Base declares no result for them. Functions of the type's own module with declared results pass (`OwnValue`, `OwnOr`), and so does reading the field; making an empty one and pushing do not (`OwnMake`, `PushMissing`). Part 2 needs declared rows for them beside the type, or stage `own`'s.
- **The library must be repaired first:** `@implement Base.Equatable S{T} where {T <: Base.Equatable}` overflows the stack for every such type. One line (`probe/library-fix.patch`; `logs/so-before.log`, `so-after.log`).
- **`x === missing` is always false** and passes the check.
- Comparing with a plain value makes 18 ambiguities with the boxes' own methods, each a warning at the membership. Joint methods should end them (not tried).
- Finding 1118 stays for unions that plain code brings.
- **Not shorter for sure:** the ports' two union families become two `Option` families. I expect about as many lines as now.
- **Would show it wrong:** users who compute with gaps more than they drop them (the `map.` lines); silent errors as in §5 met in practice; typed ports that need the private field.
- **Other small unions, listed, not changed.** `Union{Nothing,T}` in fields and arguments: ODECore 13 lines, TraitRodas 2, TraitIndexing 4; the results of `tryparse` in CSVCore and Uncertain; some 50 in the library's own code. All mean "no such thing", and a test narrows them. I would leave them. `Union{Missing,T}`: only TraitTables, TraitCSV, TraitMakie.

## The alternative I would weigh

**Comparisons with a plain value that give an `Option{Bool}`** (`t.conc .> 1`). Then `coalesce.(t.conc .> 1, false)` stays as written today, for `<` too, and `if x > 1` is still an error, since an `Option{Bool}` is no `Bool`. SE-0121's objection was to a `Bool` answer. Against it: `==` gives a `Bool` and `<` would not, and it opens the door to arithmetic. I propose to start without it. It can be added later without breaking code; the other way round it cannot.
