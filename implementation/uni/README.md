# uni: may a type variable be a union? (E-1012)

A count for a decision; no rule changed. The question is finding 1118: `f(v::Vector{T}) where {T}` is checked with `T` as one concrete type, is called with `Vector{Union{Missing,Float64}}`, and raises.

- **The proposed rule.** A variable stands for one concrete type. A method takes a union there only if it also passes a second reading, in which two values read at `T` may be of two types. Every other call at a union is refused at the caller's line.
- **The other rule** (mine, found on the way). A call at a union is asked at its own types: what a build says of it, and a call inside it that no method takes is a fault, at Julia's own types too.
- **Builds:** TraitWorld branch `uni` d61cb28 (from `unified` 6abfa9a), Julia b0e918e1c4 (`wt/memr-juliab`, only read), plain packages on Julia 1.13.2. The heads of the ports are in each log's first line.

## Result

- The proposed rule refuses 71 of the 73 wrong random calls it answers, and 364 of the 1418 right ones (26 %). It takes 2 calls that raise. For 90 calls it gives no answer (`logs/gen-table.log`).
- The other rule refuses all 140 wrong calls and 32 of the 1440 right ones (2 %); 24 of the 32 do not build today (same log).
- The other rule as measured has one hole, which the random programs do not reach: a union one arm of which has no method (`isless(v[1], v[2])` at `Union{Int,String}`) counts as built (`logs/cases.log`).
- The CSV session needs neither. Every step that must work passes both rules, and no package has to change (`logs/session.log`).
- **I recommend the other rule**, with that hole closed.

## 1. The second reading

`Bounds.union_reading(m)` and `Bounds.union_verdict(m)` (`src/bounds_union.jl`, 168 lines; 24 lines in `bounds.jl`, behind flags that no check sets). Not to be merged.

**The engine's reading for a trait's parameter at a place does not carry over.** It reads the parameter at a box. `Vector{T}` with `T` at a box is one type, `Vector{Any}` or `Vector{Dynamic{X}}`, and says nothing of `Vector{Union{A,B}}`. What carries is that the engine takes a signature with a union of stand-ins and splits a union at a call. So the second reading is the same check at `T = Union{S1,S2}`, two fresh stand-ins under the bound.

It needed five rules more:
- An arm in which the two parts become one type (`Vector{Any}`) is no union, and is skipped. Without it `T[]` and `push!` were refused.
- The reading is closed over calls: a declared function called at a union must pass too. Without it 5 random programs passed and raised (seen on an earlier build of this stage, whose log is not kept).
- A value whose trait leaves its parameter open (an item of a `Vector{Column}`) may be at a union too, and counts as such a call.
- A test (`x isa Floatable`) narrows each part of the union. Without it `floats` and `summarize` were refused.
- A closure over a value at a union is a union of closure types.

**Some readings do not end.** Julia's own type intersection does not come back for a `convert` to `Box{Union{S1,S2}}` from `Union{Box{S1},Box{S2}}` (`subtype.c`, from the engine's `lookup`). The scripts kill such a reading and go on. A rule in the check would have to solve this first.

**The first reading stays as it was.** Stage `sole`'s `states.jl` over the twelve modules gives the same states, faults and lacks as its own log: no difference (`logs/states-uni.log`). No gate and no full oracle was run.

## 2. The count

An entry counts where a variable stands inside a type: a container's or a struct's parameter, a trait's parameter. Log: `logs/summary.log`, made from `logs/count-f.log` and `logs/count-<module>/`; it lists each entry that does not pass, with the statement.

| Module | Entries | With such a variable | Pass both | Pass alone, not with what they call | Do not pass | No answer |
|---|---|---|---|---|---|---|
| TableCore | 26 | 18 | 18 | 0 | 0 | 0 |
| CSVCore | 18 | 6 | 4 | 0 | 2 | 0 |
| PlotCore | 108 | 2 | 2 | 0 | 0 | 0 |
| Backend | 24 | 0 | 0 | 0 | 0 | 0 |
| TraitArrayTools | 13 | 13 | 11 | 1 | 1 | 0 |
| ODECore | 156 | 132 | 96 | 7 | 22 | 7 |
| RingBuffers | 21 | 21 | 19 | 0 | 2 | 0 |
| SortedMaps | 33 | 32 | 29 | 2 | 1 | 0 |
| TextTables | 32 | 7 | 7 | 0 | 0 | 0 |
| Numerics | 47 | 36 | 10 | 4 | 20 | 2 |
| Uncertain | 91 | 71 | 15 | 0 | 54 | 2 |
| Lab | 36 | 0 | 0 | 0 | 0 | 0 |
| **all** | 605 | 338 | 211 | 14 | 102 | 11 |

The 127 that do not pass, by what decides (a script sorts them by the function named, so a border case may stand in the neighbouring group):

| Pattern | Entries | Example |
|---|---|---|
| arithmetic | 60 | `total += f(x)` (Numerics.jl:39): no `+` of `S1` and `S2` |
| a type made from a value | 29 | `Measurement(a.val + b.val, …)` (Uncertain.jl:60) |
| a store or a conversion | 19 | `[f(window) for x in items …]` (RingBuffers.jl:116): `convert(S1, ::S2)`; `convert(E, 1.0 - θ)` (TraitArrayTools.jl:69) |
| a comparison | 2 | `a.val < b.val` (Uncertain.jl:104) |
| the engine's limits, and readings that do not end | 14 | `indexed_iterate` in `show` (SortedMaps.jl:165) |
| my instrument | 3 | ODECore's `parameters_at` is charged with `Cairo.getproperty`, which could take the call by its trait |

`mapvalues` (SortedMaps) does not pass the first reading either.

## 3. Is a pass true?

**The packages.** Each passing entry was called at `Union{Missing,Float64}` and `Union{Int,String}`, or at `Union{Float64,Float32}` or `Union{Int,Float64}` where its bound admits only those. Of ODECore's 96 only about 20 were called. Logs: `logs/calls-comp.log` (210 calls, against the plain packages), `logs/calls-ports.log` (against the plain computation beside each).
- No passing entry gives another value than plain code. Six rows differ in the type of a `Pair` that the typed package writes (`first`, `last` of a `SortedMap`), two where the plain package raises and the typed one does not, and three are the package's own error message.
- **Passing entries that raise:** all of `SortedMap` that places a key at `K = Union{Int,String}`, and TableCore's `sortby` by such a column. The call is `isless(::Int, ::String)` in Julia's sort code. Plain code raises too. `K = Complex{Int}`, one type, raises the same way. So a union is not the cause: the bound does not state the order. SortedMaps' check names it (`LACKS` in `logs/states-uni.log`), TableCore's does not.
- Uncertain's 15 are true only of values made around the constructor. The constructor itself raises at a union (`zero(T)`), and the reading refuses it.

**What it refuses that works today** (`logs/calls-refused.log`, 20 calls of refused entries). 11 work: `mean` (two), `quantile`, `median`, `trapezoid` at `Union{Float64,Float32}`, and `rolling`, `get!`, `show` at both other unions (`median` gives the plain value as a `Float32`). 9 raise: `var`, `std`, `standardize!`, `rollingmean`, `linefit` (three), `rk4step`, `integrate`.

**The random programs** (the reviewer's 922 groups of `../engrev`; `logs/gen-table.log`, from `logs/gen`, `logs/gen-killed`, `logs/gen-alt`). 1591 calls at a union:

| | Right | Wrong | Wrong at one part alone too |
|---|---|---|---|
| The proposed rule takes | 1054 | 2 | 7 |
| The proposed rule refuses | 364 | 71 | 3 |
| It does not end | 22 | 67 | 1 |
| The other rule takes | 1408 | 0 | 2 |
| The other rule refuses | 32 | 140 | 9 |

- The last column is no question of unions (an undefined name in the program).
- At `Union{Int,String}`: 12 of 13 wrong refused, 61 of 326 right refused too. At `Union{Missing,Float64}`: 61 of 327 right refused.
- 106 groups did not end as a whole. Their functions were read again to the first fault only, which a whole reading may take back.
- What refuses right programs (`logs/gen-causes.log`): `[a, b]` of two values, a function they call, a conversion, arithmetic.

**The two that pass and raise:**
- `sortperm(v)` at `Union{Int,String}` (seed 38022, `g2`).
- `zeros(T, 2)` at `Union{Float64,Float32}` (seed 15012, `g2`): `Union{Float64,Float32}(::Int)` has no method.

Both are in Julia's code, read at an open type, which promises nothing. The second is a case where the proposed rule is wrong for a union and right for each part.

## 4. The CSV session

A file with an empty cell in `conc`, read to look and read at a schema; `logs/session.log`. Both give the same.

| Step | Today | The proposed rule | The other rule |
|---|---|---|---|
| read, show, `describe`, `summary_text`, `numericnames` | works | takes | takes |
| `t.conc`, a row, iteration, `select`, `head`, count | works | takes | takes |
| filter by another column, by `.!ismissing.(…)`, by `coalesce.(t.conc .> 1, false)` | works | takes | takes |
| filter by `t.conc .> 1` | raises, names `dropmissing` and `coalesce` | the package's own error | the same |
| `sortby(t, :conc)`, `sortby(t, :hour)` | works, missing last | takes | takes |
| `floats(t, :conc)` | raises, names `skipmissing = true` | the package's own error | the same |
| `floats(…; skipmissing = true)`, `hist(skipmissing(t.conc))` | works | takes | takes |
| `hist(t.conc)`, `scatter(t.hour, t.conc)` | raises, names `dropmissing` | the package's own error | the same |
| `dropmissing`, then `hist`, `describe`, `floats` | works, a `Vector{Float64}` | takes | takes |
| read at a schema without `Missing` | raises: line, column, and what to write | the package's own error | the same |

- **No package has to change** for what must work. "Takes" is read from the verdicts of the checked methods a step runs, not from a build of the refusal.
- TraitCSV has no function that writes a file, so writing was not tested.
- One membership is false: `Vector{Union{Int,Float64}}` is a `CSVColumn` by its bound, and `parsecell!` raises (`tryparse(Union{…}, cell)`). Both rules refuse it. It needs `types = [Union{Int,Float64}[], …]`, which no page shows.

## 5. Rust and Swift

- **Rust.** `Option<T>` is one type with memberships of its own, so a variable never meets two types. `Option<T>` is `PartialEq`, `PartialOrd` and `Ord` where `T` is, and `None` is less than any `Some` ([`std::option`](https://doc.rust-lang.org/std/option/index.html); [`option.rs`](https://github.com/rust-lang/rust/blob/master/library/core/src/option.rs)). `f64` is `PartialOrd` and not `Ord` ([`cmp.rs`](https://github.com/rust-lang/rust/blob/master/library/core/src/cmp.rs)), and so is `Option<f64>`. A sum of `Option`s is an `Option`: `None` where one is `None` ([`accum.rs`](https://github.com/rust-lang/rust/blob/master/library/core/src/iter/traits/accum.rs)). The checkpoint's "a sum of an optional column is refused" does not hold for Rust: `sum::<Option<f64>>()` is the way it is written.
- **Swift.** `Optional` is `Equatable` and `Hashable` where its content is, has no `Comparable` and no `+` ([`Optional.swift`](https://github.com/swiftlang/swift/blob/main/stdlib/public/core/Optional.swift)). The order was removed on purpose, because its results are "sometimes surprising" ([SE-0121](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0121-remove-optional-comparison-operators.md)).
- **For us.** Both check a generic function once, against its bounds, and refuse the caller whose type is no member. `Union{Missing,Float64}` is no `FloatLike`, so numeric code with a bound does that today. What is open is a variable without a bound, where Julia lets the body ask more than the signature says.

## 6. Recommendation

**The rule.** A pass is given for one concrete type per variable. A call that gives a variable inside a type a union is checked at the call's own types. A call inside it that has no method for some arm is a fault of that call, at the caller's line, at Julia's own types too.

- **In checked code** a caller of known types is already asked so (stage `sole`): the case of finding 1118 is refused at the caller's line today (`logs/cases.log`). Three gaps are left:
  1. A call that may stand on a branch that does not run is not a fault (`[v[1]]`, then `push!`). At a union it should be one.
  2. An arm of a union without a method is not seen inside another package's method: `isless(v[1], v[2])`, or the package's own `g(a::T, b::T)`. The engine's reading at the call's types sees it (`read` in the log).
  3. The check of a plain program counts such a call and does not refuse it ("counted elsewhere"). I ran no build; the reviewer's had 0 errors (`../engrev`, `three-cell3-on.log`).
- **A caller that is generic itself** (`Vector{Union{Missing,T}}`) is read by the engine at that type; the reading answers as it should on the small cases (`read at` in the log).
- **The message** names the callee's statement and the way out: `dropmissing`, or a type written with `T` (`T[x]`, `Dict{T,Int}`).
- **What it refuses that works today:** 32 of 1440 random calls. 24 do not build today, mostly `hash` of a union. 8 have a call without a method on a branch that did not run. In the packages: `rolling` at both unions.
- **Lines** (judgement, not built): some tens for gaps 1 and 3. Gap 2 is either the engine's reading at the call's types, closed over calls (some 30 lines, `at_types.jl`), or a change in the build's own check, in Julia. The proposed rule is 192 lines as it stands, without the refusal at the caller and with readings that do not end.
- **Cost.** At most 0.3 s a call in `logs/cases.log`, once per method and types.
- **What it gives up.** Whether a method takes a union is then no property of its signature. A new version of a package may refuse a caller it took before, as with any code in Julia, and unlike Rust and Swift. An author who wants the promise writes `Vector{Union{Missing,T}}`.
- **What would show it wrong:**
  - a call at a union that passes, builds and raises, after gap 2 is closed;
  - packages in which many right calls are refused, more than the 2 % here;
  - callers for which the types are neither known nor a union written with `T`.
- **What would show the proposed rule right after all:** the promise in the signature is wanted more than the quarter of right calls it refuses.

The engine's reading at the call's types refuses one right case today: `x isa Floatable && Float64(x)` at a union of Julia's types ("a test narrows"). The narrowing rule of section 1 would have to hold there too.

## What I chose

- The other rule, its measurement and the recommendation.
- Two parts stand for a union of any number. Unions of three and four parts were only run in the small cases; all behave as two do.
- `Type{T}` alone, `x::T` and a tuple's element do not count as "inside a type": there `T` is the value's own type.
- Unions for a bound: `Union{Int,Float64}` (`Equatable`, `Comparable`, `Arithmetic`), `Union{Int,UInt8}` (`IntegerLike`), `Union{Float64,Float32}` (`FloatLike`).

## Files

- `count.jl`, `uni-count.sh`, `uni-part.sh`, `summary.py`: section 2. `calls_ports.jl`, `calls_comp.jl`, `calls.sh`, `calls_refused.jl`, `uni-refused.sh`: section 3.
- `gen_union.jl`, `uni-gen.sh` (`ALT=1`: the other rule), `uni-killed.sh`, `gen_table.py`, `causes.py`: the random programs.
- `session.jl`, `uni-session.sh`: section 4. `cases.jl`, `at_types.jl`, `uni-cases.sh`: the small cases, five questions each.
- `uni-states.sh`: the first reading against stage `sole`. `uni-pre.sh`: the packages precompiled; first.
- Each script says in its first lines how to run it, through `tools-local/onnode.sh`.

## Addendum (the main session, 2026-12-26): when does a union satisfy a bound?

The user's question: a union should not satisfy a trait bound because its parts do. Today it does: a bound is a subset test (`Union{Int,Float64} <: Arithmetic`), while the trait's operations are stated of two values of one type (`+(a, b::Self)::Self`). `bound_at_union.jl`: `f(v::Vector{T}) where {T<:Arithmetic}` takes the vector, `g(a::T, b::T)` raises at its two elements.

**A rule between the two:** a union satisfies the bound where the trait's contract holds with `Self` the union. `contract_at_unions.jl` ran the operations at one value a part (`logs/contract-at-unions.log`), beside the bounded calls of `logs/gen-alt`:

| Bound, union | By its parts | By the contract | Right calls | Wrong calls |
|---|---|---|---|---|
| `Equatable`, `Union{Int,Float64}` | yes | holds | 170 | 11 |
| `Comparable`, `Union{Int,Float64}` | yes | holds | 136 | 9 |
| `Arithmetic`, `Union{Int,Float64}` | yes | holds | 157 | 12 |
| `IntegerLike`, `Union{Int,UInt8}` | yes | holds | 174 | 13 |
| `FloatLike`, `Union{Float64,Float32}` | yes | fails: `zero`, `one`, `convert` of the type raise | 142 | 34 |

- Of 779 right calls the rule keeps 637, where "a union never satisfies a bound" keeps none. It refuses 34 of 79 wrong ones.
- `Comparable` at `Union{Int,String}` fails (`isless`), `Equatable` at it holds.
- The 45 wrong calls left, and the 61 at a variable without a bound, need the check at the call's own types (section 6): what they do is not stated by a contract.
- A probe with one value a part, not the check of a membership. It says nothing of the ports.
