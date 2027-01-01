# noread (E-1016): a package's check rests on what is declared

**The rule.** A package's check answers a call by one of three:
- at an open value: a declaration, a builtin's meaning, or the module's own code;
- at known types: the build's question;
- otherwise the call is refused at its line, and the message says what to write.

Julia's code is read at an open value nowhere. A pass rests on declarations, which another fully typed package is held to by its own check. Where no declaration can stand, a gap is left: see "The holes that are left".

| | Base of the comparison ("before", `A=base`) | Built (`A=noread`, branch `noread` of each) |
|---|---|---|
| julia | f8d7124bbc (`tjoin`) | 520eafd917 |
| TraitWorld | eee5c84 | 3906902 |
| TraitTables | 1167d9a | 21f595b |

TraitDifferentialEquations aecc5dc, TraitCSV 6e96d88 and TraitMakie 54c8492 are unchanged. The base is the merge of stage `tjoin`, which this branch holds: no head before it is compared.

**State (2027-01-01).** Complete on these heads: the code, the gates, the conditions of the brief, the nine oracles.

- Measured on TraitWorld e7e5394, 24 lines before the head: upstream's packages with the library loaded, and the 23 calls of the standard libraries (1198). Those lines change only how the check answers `coalesce`, `skipmissing` and a function given to Julia's code. Everything else ran on the heads above, or asks Julia's tree alone.
- **Not merged with stage `result`,** which goes first. To run on the merged heads: the nine oracles, `passes.sh`, n86 and n399 with every item type, `every_at.sh`, `random.sh`, `times.sh`.

# Results

| Condition of the brief | Result | Logs |
|---|---|---|
| No right entry of the twelve modules is lost | **Met.** 651 of 657 pass, as before, and the same entries | `logs/times.log`; `passes.sh`, `times.sh` |
| Lines changed in packages | 1 in TraitTables (`@assume sortperm(v)::Vector{Int}`); in `comp`, 13 in SortedMaps (one `@assume` more at `m[k]` in `pop!`), one `@assume` less in RingBuffers | the diffs |
| **Lines deleted** | TraitWorld `src/`: 1476 deleted, 986 added (28,717 lines before, 28,227 now). `bounds.jl` is 660 lines shorter, `composing.jl` 275, `rows.jl` 526 longer. Julia: 12 deleted, 268 added, all but 9 of them rows | `git diff f8d7124bbc`, `git diff eee5c84` |
| The holes of `override.sh` | 78 with the calls of the head before, 95 there. 21 of them are at a call of the entry itself, 57 inside Julia's code. 5 templates of 327 crash Julia, 24 before | `logs/engrev/override-*.tsv`; `holes.py` |
| Random programs: wrong ones that pass | Of the 2280 groups that both heads checked, 17 wrong ones passed before and 25 pass now: 4 are refused now, 12 are new. All 12 raise, or do not build, at `T = Union{Int,String}` alone, but one (10012, a captured variable that Julia boxes). The base refused them for another call. See "The holes that are left". No group passes wrongly by a row | `logs/engrev/gen-*.tsv`; `gens.py` |
| Random programs: right ones refused, by call | Of the 2280 groups, 328 right ones are no longer refused in the first package, and 66 right ones are refused now: see "What is refused now" | the same |
| Usual programs, written by hand | 547 programs at any type: 390 passed before, 435 pass now (73 gained, 28 lost). 321 of them at `T <: Shape`: 241 before, 256 now (43 gained, 28 lost). Of the 28 lost, 14 raise at some type, 2 at a union, 12 are right | `logs/programs.log`; `programs.sh`, `programs.py` |
| Each exported function of Base at 71 shapes of arguments | 5369 calls of 393 functions. 3987 passed before, 2305 now: 1813 refused now (179 functions), 131 gained (43). **Of the passes before, 52 raise at a type with no operation; now none does.** Most of the 1813 are shapes nobody writes (`promote(d)`, `issubset(m, x)`) | `logs/every.log`; `every.sh`, `every.py` |
| The same calls that pass, run at 24 item types whose methods differ | A function at a shape: 2158 passed before, and 160 of them raise a `MethodError` at some type (66) or give a value the written result does not take (94). Now 1227 pass and 39 do (17 and 22), by three patterns: see "How a row is known to be right" | `logs/every-at.log`; `every_at.sh`, `every_at.jl` |
| 427 single operations of `engrev` | 338 passed before, 369 now: 39 gained, 8 lost, each with a line in "What is refused now" | `logs/engrev/table-*.tsv`; `lost.py` |
| The messages of a first package | See "The messages" | `logs/messages.log`; `messages.jl` |
| Time of each package's check | 64.7 s in all, 77.6 s before (least of three rounds). Lab needs half of what it did; RingBuffers 1.5 s for 1.4 s | `logs/times.log` |
| `using TraitWorld` | 0.27 s, 0.28 s before (median of 9). A run on another node was uneven for both and is set aside: 0.34 s in seven rounds and 0.28 s in two, the base the other way round | `logs/load.log`; `load.sh` |
| The rows hold for Julia's methods and upstream's | n86: 544 methods in its list, 354 before. n399: 375 rows, 385,000 calls at 27 item types, no row wrong. Upstream (CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5 and what they load): 1784 methods stand within a row, 18 return another type, all of `show` and `showerror`, as before | gates n86, n399; `logs/census-base.log` |
| Plain code as fast | Thirteen programs. The six short ones at 400 calls: -3.6 % to +1.2 % instructions against the base, within the spread of one head's runs. The longer seven: -3.6 % to +0.2 %. Upstream's four packages load and print the same, the library loaded first or not (`logs/upstream.log`) | `logs/plaincount.log`; `plaincount.sh` |
| The random programs of `edge`, `drops`, `late`, `cycle` | No stale answer, and every count is the base's (`../tjoin/logs/random/`). The same three image runs of `late` (seed 25) crash on both | `logs/random/`; `random.sh` |
| The audits of chains of types and of equalities of types | The same as the base's: 66 places and 0 verdicts gone; 52 places | `logs/chain_walks.log`, `logs/type_equalities.log` |
| The nine oracles | All nine ran on the built heads (experiments 0f37d17d9). No failure that is not known: corpus 479 of 484 with the 5 expected ones, gates 350 of 352 (n75, n130), lib 29 of 29, `mbuilds` and `sagc` clean, `suites` 2 known (E-373), `base` 2 known, `scan` 2 known, `record` 492 known (509 on the base) and none the base does not have | `../oracle-runs/noread/summary.md` |

# What went

- **The reading** (`read_call`, `readable`, `read_arm!`, `OpenCall`, the depth and arm limits, what a read frame noted).
- **The `lacks`** of a read call, and their second check at the caller (`note_lacks!`, `lacks_through!`, `say_lacks!`).
- **`read_again!`:** a frame read a second time when an answer it used had changed.
- **Rule 14's residual,** and its words "given N calls read from Julia's code".
- **Rule 19's net,** all of it (`check_added_behaviour`, `AddedBehaviour`, the residuals kept in an image, `JULIA_TW_SECOND_NET`): 275 lines of `composing.jl`. It asked again what a pass read from Julia's code. Nothing is left to ask, and a load does no such work.
- **Two ways to read a variable bounded by a trait.** `x::T where {T <: Shape}` was read at the trait's box where `T` stood at arguments alone, and at a stand-in elsewhere. It is read at a stand-in everywhere (see "A named variable").

**What stays: one lookup for each call at an open value.** The call's own signature is still looked up (`lm` in `call_rule`, for the library's methods at a box). It is kept with the verdict. So a later package's method at its own item type makes that entry be checked again; it passes again. Dropping it would save work, and is not done.

Also kept: the reading of the module's own functions (the third answer of the rule); a build's question at known types, and what a box may lack there; `collected`'s one question, what a comprehension's array is made of where it has no item, which the language decides; the residuals of an `@assume`, of another package's check, and of an abstract type's membership.

# What is in its place

**In Base, rows** (`base/declared.jl`, 251 lines added). A row says what a function returns: text (`string`, `join`, `parse`), containers (`collect`, `copy`, `m[:, j]`, `append!`, `reverse`, `union`, `merge`, `similar`, `zeros`), tests, and the order's functions (`max`, `sort`, `maximum`). `Random` declares `shuffle`; Base declares `rand(v)`. **A method of another package is held to a row:** a fully typed package whose `maximum(::Vector{Mine})` states nothing is refused (gate n398).

**In the library, tables of what Base does with the items** (`src/rows.jl`). They ask the calls that Base's function makes, each as any other call at an open value: `maximum(v)` asks `isless(T, T)`, `map(f, v)` asks `f(T)`, `v == w` asks `==` of the items, `zeros(T, n)` asks `zero(T)`, `T[x for x in c]` asks the conversion to `T`. A line of a table says what the function means; it reads no code.

**In the compiler, two repairs of a declared result at a call's types** (`declared_result_at`, 1192).

## How a row is known to be right

1. **n86** reads Julia's methods against the rows. Most methods stand at abstract types, where inference says `Any`, so its list of "wider" ones is long (544) and proves little.
2. **n399, new, calls them.** Each declared function at 1300 shapes of arguments and 27 item types: concrete ones, small integers, a trait's members, unions with `missing`, an `Option`, abstract types. What a call returns must lie in every row that takes the call. It found five wrong rows that n86 had listed or passed: `pop!(d)` (a pair of the values' own types), `isdisjoint` of two arrays (`missing`), `getindex` and `haskey` of any `AbstractDict` at any key (`pairs(v)[[1, 2]]` is a vector), `hcat` of vectors (a comprehension). All five were rows of this stage.
3. **`every.jl` checks the requirements.** A row states a result, not what it needs. So a program could pass and raise a `MethodError` at a type with no operation. The script calls each exported function at such a type too. Before this it found `zeros(T, n)`, and the order of tuples, pairs and vectors (`maximum(x -> (x, 1), v)`). Both pass on the base as well. Now none of its 1083 passes raises so.
4. **`every_at.jl` checks the library's tables.** `every.jl` runs a call at one item type with no method of its own. A line of a table may hold only for Base's default method. So each call that passes is run at 24 item types: `Option`s, unions, abstract types, a `Some`, types. It came of a failing oracle (n381) and found two wrong lines, both of this stage: `coalesce(x, d)` at an `Option{T}` was answered `Option{T}` and gives a `T`; `skipmissing(v)` of `Option`s was given the wrong type. Both lines now ask for Base's default method, and `skipmissing` of `Option`s has a line of its own. Three patterns are left:
   - `max`, `min`, `maximum`, `minimum`, `extrema` at `Comparable` raise at an `Option` (1196). `maximum` and `minimum` passed before, too.
   - `T` itself is taken for a `DataType`, which a union is not (1197). As before.
   - `==(x)` and the like, where `x` is a type: a `Fix2` of `Type{Int}`, and the row says `DataType`. It shows only where a function writes the `Fix2` as its result.

## A named variable

The brief's first builder opened a value at a trait's box, as `something(x, 2)` at the box said what is not so at `Nothing` (1190). Two arguments `x::T, y::T` at the box then became two different members. So `[x, y]`, `T[x]`, `Set([x])`, `Ref(x)`, `x => 1`, `fill(x, n)` were refused at `x::T where {T <: Shape}`, where no other argument named `T`. No gate, no random program and no package saw it: each has a `Vector{T}` beside. The repair is a simpler rule: a variable is a stand-in everywhere, and the box is what an argument with no variable is (`x::Shape`). `programs.sh` asks each program at a trait's bound too, and finds no such loss (Of 321 programs that pass or not at any `T`, one passes there and not at `T <: Shape`: `typeof(x)::DataType`).

# ODECore's two entries

`solve_core` and `init_core` were refused because a list never matched. `KEEP_ANSWERS` names the functions whose answers a call at known types keeps. It held their types (`typeof(map)`), and `isfn` compares functions. So it has been empty in effect since 2074ee6. It did no harm until this stage's 2330ac6, which asks Base's tables at known types for a function that is given code, and excepts the list. Repair: the list holds the functions (TraitWorld 0cfc82a, 1193).

# The 22 entries that did not pass without reading

16 of them passed by the reading, 6 did not pass at all. Without reading:

| Entries | The call | What answers it now |
|---|---|---|
| RingBuffers `copy`, `pop!`, `pushfirst!`; SortedMaps `countmap`, `mergewith!`, `pop!` | Base's fallback for a container of one's own (`lastindex(v)`, `isempty(d)`, `get!(d, k, x)`) | `by_shape`: Base's method asks the container's own `size`, `getindex`, `iterate`; rows at `AbstractDict{K,V}` |
| RingBuffers `show`; SortedMaps `show`; ODECore's two `show` | `join(io, v, ", ")`, `IOContext(io, …)` | rows |
| Uncertain `hypot`, two `parse` | `typemax(T)`, `tryparse(T, s)` | rows |
| TableCore `summarize`, `typetext`, `takecomplete` | `&` of tests, `nonmissingtype(T)`, a conversion at a column of any items | rows |
| Lab 1, SortedMaps 2, TextTables 2, ODECore 1 | not Julia's code | refused as before |

Four calls of other entries are stated too:
- three sort at a type with no order: TableCore `sortperm_col` (an `@assume`), and SortedMaps' `searchsortedfirst` and `searchsortedlast`, now `place` and `upto`, each with an `@assume`;
- SortedMaps `pop!(m, k)` at a key of any type: `m[k]` has an `@assume`. Every argument of `getindex` counts for whose a method is, so the key's owner may have a method there, and the module's own code is not the whole answer.

# The holes that are left

`override.sh`: a package A passes. A second fully typed package B passes too, and adds a method at its own type to a function that A calls, with another result. Then A's function is called at B's type. A hole: it raises, and a third package C that makes the call passes.

| Holes | B adds a method to | At | Why it is still open |
|---|---|---|---|
| 14 | `foldl`, `reduce`, `argmax(f, v)`, `minimum(f, v)` | `Vector{Mine}` | The result depends on the code given, so no row can state it. A table of the library answers |
| 5 | `getproperty` | A's own `Box1{Mine}`, a pair | A field's read is a call, and B's type is in its signature |
| 2 | `ifelse` | two values of `Mine` | The same |
| 57 | what Julia's own code calls inside: `getproperty` of a `Generator`, `Memory`'s `getindex`, `mapfoldl_impl`, `Iterators.rest`, `Order.lt`, `partialsort!`, … | `Mine`, or a container of it | A's check does not look there, by the rule. A row says what the whole call returns, and B breaks Julia's method under it |

The first three kinds, 21, are of the calls that an entry's own check asks (`override`). The last are found with the calls that the head before asked (`with`: the same list on both heads). None is new: each call was a hole before, or was refused. One change of the ownership rule would close all but six (1194).

A second kind stands beside them, found by the random programs: at `T = Union{Int,String}` a constructor that infers its parameter, `Box1(x, n)`, takes the value's own type, and the result is no `Box1{T}`. This is the open question of findings 1118, 1141 and 1161, and this stage does not touch it.

# What is refused now, and passed before

Counts: right random groups of 2280, and right ones of the 547 usual programs at any type.

| The call | Groups | Programs | Why | What the message says to write |
|---|---|---|---|---|
| `something(y, x)` | 22 | 0 | At `T = Nothing` or `Some` the answer is no `T` | `y === nothing ? x : y` |
| `sum(v)`, `prod(v)`, `cumsum(v)` at `IntegerLike`, `Arithmetic` | 15 | 0 | Small integers give an `Int` | `foldl(+, v)`, `accumulate(+, v)`, or a bound by `FloatLike` |
| `push!([x], y)`, `copyto!([x, x], v)`, `insert!`, `sort!` of `[x, y]` | 8 | 0 | `[x]` holds items of `x`'s own type, which may be below `T` | `T[x]` |
| `count(==(x), v)` at `Comparable`, `Arithmetic` | 7 | 0 | `==` may be `missing`: neither trait says it is a `Bool` (1196) | `isequal(x)`, or a bound by `Base.Equatable` |
| `isless`, `sort`, `maximum` at a `T` with no bound | 5 | 0 | They raise at a type with no order | a bound by `Comparable` |
| `x < y`, `clamp` at `Comparable` | 3 | 0 | The trait states `isless` only (1196) | `isless(x, y)`, or `FloatLike` |
| a `T` or `nothing` given as a `T` | 4 | 0 | The run may raise | a test before it |
| `skipmissing(v)` at any `T` | 2 | 0 | At items that are `Option`s it gives what they hold (`every_at.jl`) | `[x for x in v if x !== missing]` |
| `rand(T)`, `mean`, `quantile`, `tr`, `@sprintf` | 0 | 5 | The standard libraries declare nothing (1198) | `@assume` |
| `pairs(m)`, `sort(m; dims)`, `Iterators.rest`, `Iterators.partition`, `rand((x, y))` | 0 | 5 | No row. Each is rare; each could have one | `@assume` |
| `Shape[v; x]`, `mapreduce(area, +, [x, y])` at two `Shape`s | 0 | 2 | A `Shape` may be an array itself; `[x, y]` of two types has no stated item type | `push!(copy(v), x)` passes, the message offers `@assume` only; `Shape[x, y]` |

Not counted there: 14 of the lost programs are wrong at some type (the order of `(x, 1)` with no order of `x`, `m[:, 1] = x`, `Ref{T}(n)`), and the message names the call that raises.

`typeof(x)::DataType` passed at `x::T where {T <: Shape}` and is refused; with no bound it passes.

# The messages

As a user of a first package reads them, for the ten most frequent refusals of the random programs and three more (`logs/messages.log`). Each names its line. Written as the message says, each of the 13 passes.

# Findings

Ready for the findings list.

- **1190** A value at a trait's box, or typed by its set, was answered by Julia's code at the box: `something(x, 2)::T` at `x::T where {T<:Base.Equatable}` passed, and at `Nothing` gives 2 for a `T`. Repaired: the value is open, and a named variable is read at a stand-in, never at the box (gates n395, n396).
- **1191** `something(findfirst(…), 0)::Int` was refused where the union came from a declaration. Repaired (`by_parts`; gate n396).
- **1192** A declared result at a call's types (`declared_result_at`): a union was not narrowed member by member, so `z === nothing ? … : z[1]` on `iterate([x, x])` was refused; a variable bounded by another was given bare, and raised a `TypeError`. Both repaired (gates n396, n86).
- **1193** `KEEP_ANSWERS` held the types of functions where the functions are compared, so it never matched, since 2074ee6. It cost ODECore's two entries on this branch. Repaired.
- **1194** Open. A package may still add a method at its own type that changes what a passed one rests on: 78 cases of the override test, 95 before. 72 are at a container of Julia's or of the first package with the type among its parameters (`foldl(g, ::Vector{Mine})`, `getindex(::Memory{Mine}, ::Int)`, a field of `Box1{Mine}`). Proposal: a method there is the container's owner's alone, unless a declaration opens the function. The other six are `ifelse` and `Base.Order.lt` at values of `Mine`: Base closes them.
- **1195** Open, and older. The question of a build at known types takes the conversion of an `Any` to the declared result. So C passes in some cases of the override test, and the program raises.
- **1196** Open. `Comparable` states neither `<` nor `==` to a `Bool`. `x < y`, `clamp` and `count(==(x), v)` are refused at it, with messages that name `isless`, `isequal` and the traits that state them. Proposal: `Comparable` extends `Base.Equatable` and states `<` as `isless` does. **And an `Option` is a member whose `max` and `min` raise** (stage `opt`'s choice), while the rows state both at `Comparable`: `maximum(v)` passes and raises at a `Vector{Option{Int}}`, before this stage too. Either an `Option` is no `Comparable`, or its `max` is by `isless`.
- **1197** Wrong programs passed, before this stage too, and raised or gave another type: `sum`, `prod`, `cumsum` at `IntegerLike` or `Arithmetic` (small integers give an `Int`); `zeros(T, n)` at any `T`; the order of tuples, pairs and vectors of a `T` with no order; conversions in a constructor (`Vector{Int}(v)`, `Dict{T,Int}(1 => 2)`). Repaired: each is refused, and the message names what to write (gate n396). Also repaired: a function that a call gives to Julia's, at known items it does not take (`map(srt, [[P1(1)]])`, `foreach`, `get(abs, d, k)`, `foldl(+, ["a", "b"])`), was only noted, as no build is sure that there is an item (corpus CE19; gate n396). Open: a variable's type is taken for a `DataType`, so `g(v::Vector{T})::DataType = T` passes and raises at `T = Union{Int,Missing}`.
- **1198** Open, a tension. **The rule needs a statement for every function of Julia's over an open container.** Base's most used ones have it. Of 23 usual calls of `Random`, `Statistics`, `LinearAlgebra` and `Printf`, 10 passed before, 5 pass now (by rows this stage adds for `Random`), 13 never did. Broadcasting, `v + w` and `x * v` have no statement, before as now. Proposal: each standard library declares its functions beside them, and a declaration also says what it asks of the items (`maximum` asks `isless`); then the library's tables go.
- **1199** `substitute` left a stand-in in the bound of a variable of a result. A right program was refused with "a statement typed outside the engine's rules". Repaired (gate n395).

Finding 1200 (a join reads declared supertypes only) changes no row of this stage: each row's containers have one item type, and the join of a type with itself is the type. n399 has a `Vector` of a trait's members among its items.

Deviations: none new. C-331 to C-333 and T-289 to T-291 are free.

# Changed expectations

| Test | Before | Now | Why |
|---|---|---|---|
| n93, n95 | rule 19's net at a load | deleted | The net is gone. What they guarded, a later method that changes a passed function, is n397's |
| n376 | "given N calls read from Julia's code" | deleted | No such residual |
| n80, n83 (rules 9, 14, 16, P1), n263 | the words "left to dispatch", "undeclared function at an open value", "read from" | "no method for some type of the call", "nothing states what …", no note | The one message of the rule. Each program is refused as before |
| n86's list | 354 methods wider than their row | 544 | More rows. Each new one holds at values (n399) |
| n86, the readings | in one process | in eight, side by side | One took 25 minutes and 24 GB, and was killed in the oracles (3.5 GB and 128 s before): a method of Base's is read as a package's own code, whole. Every check is as it was |
| n381, two vectors of one item | `w = [v[1]]; push!(w, v[2])` passes | refused; `T[v[1]]` passes | `[x]` holds items of `x`'s own type: at a `Vector{Real}` the program raises (`push!([1], 2.5)`) |
| `test/declsigs.jl` | `==` has 2 rows | 4 | `==` of two sets, and `==(x)`, a function |
| n86 "each row is met by a call" | its own calls | n399's, whose calls meet every row at a container | One place for it. n86 keeps its 567 checks at values |
| n86 "copy keeps the item type" | rows of `copy` at `Array` alone | at `Dict`, `Set` and a view too | More rows |
| n86's partial declarations | five functions | `delete!`, `rand` too | A row with an `Any` place, and no method at a type that has none: the check asks for the method |
| n239 | the counts of kept questions | asks counted at the module's end | The reading's questions are gone |
| n250, n251 | four known false refusals, `sort!` by a key, `ntuple` with `Val`, `extrema` | they pass | A gain |
| n250 "a type test by identity in it" | refused where a branch asks `sizeof` | two rows: `sizeof` passes, a call of no method is refused | `sizeof` of any value has a row |
| n252 | a later plain method of `isassigned` ends 5 verdicts | 4 | `isassigned` has a row: its method is held to it |
| n253, n395 | assume `reverse!`, `append!` | assume `circshift!`, `permute!` | The former have rows, so an assumption of them is none |
| n257 | 16 checks, two by `lacks` | 15 | `lacks` is gone: a sort at any type is refused at its line. `CLack` is bounded by `Comparable`; `foldr` is the assumed one, since `sum` passes |
| n296 | P3, the net's place | deleted from it | No net |
| n297 | TableCore has no assumption | one, `sortperm` | See "The 22 entries" |
| n352, `settle.jl`, `turn/*.jl` | sorts at any `T` | bounded by `Comparable` | They raise at a `T` with no order |
| n369, `own/probes/rows.jl` | a variant that reads and one that does not | the one that does not | The rule |
| `asks-allowed.txt` | places that ask Julia's inference | fewer | Code deleted |
| corpus CB93 | refused | passes | What a plain package's function does is not read, and the assumption is the module's word. The run raises, and the corpus says so |
| corpus CE07 to CE20 | `srt(v::Vector{T}) where {T}` sorts | `T <: Comparable` | The package would be refused for its sort, and the row would not ask its question. CE19 then showed a wrong program that passes, on the base too (1197) |
| corpus CB85, CB86 | passes | a bound added; refused | A sort at any type |
| `chk2/later.jl`, `comp/compose.jl`, `comp/member-ends.jl`, `engrev/override.jl` | call the net | call it where it exists | The net is gone |

# Choices of this stage (mine)

- **A value of a trait's box, of a type typed by its set, or of an abstract type is an open value.**
- **A named variable is a stand-in everywhere** (above).
- **A constructor of Julia's makes one of its type,** and converts what it is given: `Vector{T}(s)` asks `convert(T, String)`.
- **A row states a result, a table states what the function asks.** Where a function asks an operation of its items, it has a line in a table: `zeros`, `maximum`, `sort`. A row alone would pass a wrong program.
- **`sum` at known number types is what Julia adds them to** (`Base.add_sum`). At an open type with small members it is refused.
- **A row may stand at any `AbstractDict` or `AbstractArray`** where every one must answer so: `get`, `delete!`, `collect`, `size`. An array of one's own with other answers is refused by its own check (n398).
- **Rule 19's net is deleted whole,** not kept for the other residuals: none of them is changed by a later method.
- **A result nobody states is told once:** what follows from it in the same function is not said again.

# My doubts about the rule

- **It needs a row for each function, and the list has no end** (1198). Base's rows are 250 lines more than they were and cover the usual calls. The rest is refused with `@assume` as the answer. The standard libraries have next to none.
- **`@assume` is the easy answer to every such message.** A package written in haste would have many. The note "given N assumptions" is all that shows it.
- **The tables of `rows.jl` are a second statement of what Base does,** written by hand. A change of Base's makes one wrong. Gate n396, `every.jl`, `every_at.jl` and the random programs compare them with Julia at values. `every_at.jl` found two wrong lines of this stage late; what no call meets is still unseen. Requirements declared in Base beside the function ("`maximum` asks `isless`") would be the principled home.
- **A row at an abstract container binds packages that never heard of it.** A plain package's method outside a row is not refused: the build's question finds it at known types.
- **Some refusals teach a fine point:** `something(y, x)` is refused as `T` may be `Nothing` or `Some`; `coalesce(x, 0)` and `skipmissing(v)` as `T` may be an `Option`; `push!([x], y)` as `[x]` holds `x`'s own type. They are right, and a first user will not expect them. The messages now say why.

# How to run

`common.sh` names the trees. Each script says its command. `A=base` runs the head before, `A=noread` the stage, `A=plain` v1.13.2.
- `passes.sh`, `times.sh`: the entries of the twelve modules, and the time. `load.sh`: the load. `plaincount.sh`: plain code.
- `programs.sh`, `programs.py`: the usual programs of `programs.txt`. `every.sh`, `every.py`: each function of Base; `every_at.sh`: what passes there, at other item types. `messages.jl`: the messages.
- `engrev.sh table|gen|override`: the programs of `../engrev/` on these trees. `lost.py`, `gens.py`, `holes.py` read them.
- `random.sh`: the random programs of `edge`, `drops`, `late` and `cycle`. `census-base.sh`: Base's rows against upstream's packages. `upstream.sh`: upstream's packages.
