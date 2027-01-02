# What each rule for unions costs in use (E-1036, stage `columns`)

**The question.** A checked method names a type variable: `sorted(v::Vector{T}) where {T<:Comparable}`. A script calls it with a column that holds two types, `Union{Int,Float64}[3, 1.5]`. May `T` stand for that union? The user decides; no option is preferred here. What is sound was shown by the model (`formal/README.md` §9, §10). This page counts what each rule costs.

**The rules**

| Name | In one sentence |
|---|---|
| **Today** | `T` may be anything. The check of the method reads it as one type, and nobody checks the mixed call of a script |
| **B'** | as today, and where a checked method makes a mixed call, that call is checked at its own types |
| **C'** | every `T` with a name is one type, always. A word would open it |
| **Ci** | `T` is one type where the body needs it. Nobody writes or sees it |
| **S** | a trait can state "my `T` is one type" (`Comparable`, `Additive`, `Bounded` do). Any other `T` is open. Where a body needs one type all the same, the check refuses the line and the author writes `@enforce_concrete_only T` |
| **O** | as S, but the trait states nothing: it is read from its operations. `isless(a, b::Self)` has `Self` twice, so a `T` under it is one type |

S and O are the repaired forms (S', O' of `formal/README.md` §10). "One type" may itself hold a union: `Option{Float64}`, `OneOf{Union{Int,String}}`.

None of the rules is built. `rules.jl` answers for each: which variables it closes, and whether it lets a call in. It was held to the Lean model on 24 cases under 6 rules: 144 answers, 0 differ (`logs/cases.log`).

## The table

"Right" means: v1.13.2 gives the same value. "Lost": v1.13.2 gives a value and the rule refuses the call.

| | Today | B' | C' | Ci | S | O |
|---|---|---|---|---|---|---|
| **A script with the package `Groups`** (221 calls: 13 calls at each of 17 columns; part 1) | | | | | | |
| right calls taken | 146 | 146 | 73 | 127 | 127 | 127 |
| right calls lost by the rule | 0 | 0 | **73**; 19 with a word at 6 methods | 19 | 19 | 19 |
| calls taken that raise | **6** | **6** from a script; 0 in a checked caller | 0 | 0 | 0 | 0 |
| lines its author has to change | 0 | 0 | 0, or 6 words to open | 0 | 0 | 0 |
| **If keys are bounded by `Hashable`** as the references word it (part 2): right calls lost, of 111 | 0 | 0 | 48 | 19 | 19 | **39** |
| **Twelve fully typed modules,** 277 methods (part 3) | | | | | | |
| annotations that authors write | 0 | 0 | 0 | 0 | 8, and 5 lines at traits | 8 |
| methods right at a union that are closed | 0 | 0 | **184** | 0 | 59 | 59 |
| methods closed with nothing in the text that says so | 0 | 0 | 0 | **93** | 0 | 0 |
| **868 usual programs,** 652 methods: refused at their definition until annotated | 0 | 0 | 0 | 0 | 30, all of them right | 30, the same |
| **Upstream's 22 names** whose calls bind a union (part 6): let in | 22 | 22 | 0 as written | 22 | 22 | 22, or 15 with `Hashable` as worded |
| **Adding an operation to a trait can close others' methods** (part 4) | no | no | no | no | no | **yes**; once in 45 additions so far |
| **The same call can be refused after the called body changes** | – | yes | no | **yes** | no | no |

38 more right calls of `Groups` are refused **under every rule, today too**, by the bound itself: 31 because `Comparable` has no `Missing`, `Nothing`, `Date`, `Real` or `Any` among its members, 7 by `mean`'s `FloatLike`. That is twice what S, O or Ci lose. So for a script with gaps or dates in its columns the members of `Comparable` matter more than this decision.

## The strongest case against each rule

- **Today:** the check says "fully typed" and the call raises. 6 of 221 calls do, all at `Union{Int,String}` (ids).
- **B':** it does nothing for a script, where the mixed columns are: the same 6 calls raise. In a checked caller the check as it stands misses some: `isless(v[1], v[2])` inside another package's method (1141), and `sort(v)` called directly (1376). So B' needs work at the check before it holds.
- **C':** it loses 73 right calls of 146 in `Groups`: counting, grouping and joining a column with a gap are refused. 184 methods of 277 would each need the word that opens them.
- **Ci:** it loses no more than S, and nobody has to write anything. But the signature does not say what it takes. 93 of 277 methods would refuse a mixed column for a reason that stands only in their bodies, and a change of a body can take a call away.
- **S:** a column of `Int` beside `Float64` cannot be sorted by a method bounded by `Comparable`: 12 of the 19 lost calls are mixed numbers that v1.13.2 sorts. And 30 usual programs are refused at their definition though all are right at a union: their authors read a message about unions that they never thought of.
- **O:** the same as S in every count of modules and programs. It is worse at one place, and this place is common: with `Hashable` as the references word it, `isequal(a, b::Self)`, it closes every method with a key, and 20 more right calls of `Groups` are lost. And the owner of a trait can close others' methods without meaning to.

**S and O differ in two things only:** who says it (a line at the trait, or the operations), and what happens at a trait that has such an operation and whose owner does not want it closed. In 277 methods and 652 methods of programs they gave the same answer everywhere (`logs/count.txt`).

## Part 1: a package that sorts and groups

`first/src/Groups.jl`: 12 exported functions and a struct, 15 methods, written and committed before any check was run (8d898c8d5). The six functions that order values have `T<:Comparable`, the means `T<:FloatLike` and `Int`, the keys no bound.

**It passes the shipped check as written,** 19 of 19 entries (`logs/check-first.txt`). It needs no changed line under any rule. The reason is its bounds: where the body compares, the author had written `Comparable` already.

**The columns** are in `data.jl`, the judge in `plain.jl` (v1.13.2's `sort`, `sortperm`, `unique`, `extrema`, `Statistics.mean`, and plain loops for the rest), the calls on the build in `table.jl`. Each cell under each rule: `logs/table-first.txt`. Of the 221 calls v1.13.2 answers 185 and raises in 36.

| | taken, right | taken, raises | taken, wrong | lost by the rule | lost by the bound | refused, v1.13.2 raises: by the rule / the bound |
|---|---|---|---|---|---|---|
| Today, and B' from a script | 146 | 6 | 1 | 0 | 38 | 0 / 30 |
| B', a checked caller | 126 (+ 20, see below) | 0 | 1 | 0 | 38 | 6 / 30 |
| C' | 73 | 0 | 1 | 73 | 38 | 6 / 30 |
| Ci, S, O | 127 | 0 | 1 | 19 | 38 | 6 / 30 |

- **The 19** that Ci, S and O lose: the six ordering functions at `Union{Int,Float64}`, at `Union{Float32,Float64}` and at boxes of `Comparable` (18), and `mean` at `Union{Float32,Float64}`.
- **Counting, grouping, joining, `distinct`** take every column under today, B', Ci, S and O, `Any` and `Real` included.
- **The 20** of B': columns of `Any` and `Real` in a checked caller. The line is refused because it does not build into a binary. That holds under every rule and is no matter of unions.
- **The 1 wrong:** `extent` at `Option{Float64}`, under every rule (1375, below).
- C' with the word that opens `T` at the six methods with keys and values (`distinct`, `counts`, `Grouping`, `grouped`, `bykey`, `innerjoin`) gives the numbers of Ci. This is derived: the closed methods are then the same.

**What authors write to keep a lost call.** Each was run (`logs/table-keep.txt`, `logs/table-gaps.txt`, `logs/script.log`).

| Lost | The package's author | The script's author |
|---|---|---|
| sorting `Int` beside `Float64` (by the rule) | one more method for each function: `function sorted(v::Vector{Union{Int,Float64}}; rev::Bool = false)::Vector{Union{Int,Float64}}`, body unchanged | `sorted(Float64.(v))`: the values come back as `Float64`, `3` as `3.0`. `order(Float64.(v))` is the same as before |
| `mean` of mixed floats (by the rule) | another bound: `mean(v::Vector{T})::Float64 where {T<:Floatable}`, with `Float64(x)` in the loop. It then takes `Int` beside `Float64` too, and replaces both methods | `mean(Float64.(v))` |
| boxes of `Comparable` (by the rule) | nothing short | `sorted([getfield(x, :object)::Float64 for x in v])` |
| sorting a column with gaps (by the bound) | `v::Vector{<:Union{Missing,T}}` in place of `v::Vector{T}`, in six signatures. Under S and O it takes the gaps (6 calls more) and still refuses `Int` beside `String`. The result can only be written `::Vector`. Or a second method `v::Vector{Union{Missing,T}}`, with its result typed | `sorted(convert(Vector{Base.Option{Float64}}, v))`, the missing value last; or `sorted(collect(skipmissing(v)))` |
| dates (by the bound) | nothing: Base has to declare it | `@implement Base.Comparable Date` works, with a warning that the script owns neither |
| `Any[3, 1, 2]` from a comprehension (by the bound) | nothing | `sorted(identity.(v))` |
| `Real[3, 1.5]` (by the bound) | as the first row | `sorted(Float64.(v))` |

## Part 2: the two traits in question

`Hashable` is not built, and Base's `Comparable` cannot be reworded here. So `variants.jl` puts traits of the same content into `Groups`. Their members are `Int`, `Float64`, `String`, `Bool`, `Char`, `Symbol`; for keys also `Date`, `Missing`, `Nothing` and `Option` of a member. Calls lost by the rule (`logs/table-*.txt`; B' was not judged here):

| Wording | Calls right today | Ci | S | O | raise under S and O | What the check says |
|---|---|---|---|---|---|---|
| keys: `isequal(a, b::Self)` | 111 | 19 | 19 | **39** | 0 | each body passes with `T` open |
| keys: `isequal(a, b)` wide | 111 | 19 | 19 | 19 | 0 | each body passes with `T` open |
| order: `isless(a, b::Self)`, stated | 129 | 7 | 7 | 7 | 0 | – |
| order: the same, not stated | 129 | 7 | 7, **with 6 annotations** | 7 | 0 | refuses the six bodies with `T` open, as it should |
| order: `isless(a, b)` wide, at every member | 129 | 1 | 1 | 1 | **6** | passes all six. That is wrong (1373) |
| order: numbers apart, by Julia's `Real` | 141 | 1 | 1 | 1 | 0 | passes the bodies open, and refuses the surface (1374) |

- **Left aside:** in every wording the check also refuses four forwarding methods for boxes, which `@trait` writes for a package's trait over Base's `isequal`, `hash` or `isless` (`logs/check-*.txt`). Base's own traits have theirs by hand. It is no matter of unions, but it is why a checked caller, and so B', could not be judged here.
- **`Hashable`: word `isequal` wide.** Then S and O lose the same, and no wrong call is taken. Julia's own `isequal` answers for any two values. Under S the narrow wording does no harm either, as long as its owner does not state "one type".
- **Keys with a bound lose `Any`, `Real` and boxes,** whatever the rule: 35 right calls of `Groups` more than with no bound. The references want `Dict` and `Set` to bound their keys by `Hashable` in fully typed code.
- **`Comparable`: state it.** Not stated, each body that compares needs the annotation, 6 in this package, and nothing is won.
- **A wide `isless` at every member is wrong:** it takes the 6 calls that raise.
- **The form that loses least is "numbers apart":** mixed numbers sort, ids do not. It cannot be written as a trait today: `isless(a::N, b::N)` admits no `Int`, since Julia's method says `Real`. A bound `T<:Real` is no trait. Base would have to declare it, and each ordering function has two methods then.
- **Does the check read each body as it is?** With `b::Self` yes. With a wide argument no (1373).

## Part 3: the count

The twelve modules are TableCore, CSVCore, PlotCore, Backend, TraitArrayTools, ODECore, Uncertain, RingBuffers, SortedMaps, Numerics, TextTables and Lab (`count.jl`, `count.py`, `logs/count.txt`). The sum agrees with E-1034: 277 methods asked, 184 right at a union, 93 need one type.

| | S and O, the bound read at the struct too | S and O, the signature alone |
|---|---|---|
| annotations in the twelve modules | **8** | 18 |
| methods right at a union that are closed | 59 | 34 |
| annotations in the 547 programs at any `T` / the 321 at `T<:Shape` | 17 / 13 | the same |
| right methods closed there | 2 / 0 | the same |

- **Traits that state it:** `Additive`, `Comparable`, `Bounded` in Base, `CSVCell`, `Interpolable` in the ports. No other trait needs it.
- **`Tsit5Integrator{T}`** (1371): the bound `T<:StateNumber` stands at the struct, and the signature says only `T`. The check finds it by walking the signature's types and reading each parameter's bound (`stated_bounds` in `rules.jl`, 14 lines). With it 10 annotations fewer in ODECore, and 25 more accessors closed (`state`, `times`, …), which no solver calls at mixed numbers.
- **The 8 that are left:** Numerics `march` (1345); `_all_callbacks` and `ParamIntegrator`, which the check cannot read (1344), and four methods of `solve_ode` and `init_ode` that go through them; `getseries`, which hands its `T` to a closed one.
- **C':** 184 methods would each need the word to stay as open as they are.

**The refused programs.** Of the 652 methods 30 are refused at their definition under S and O (17 texts, 13 of them also with `T<:Shape`). E-1034's 12 % is 42 of 359 methods at any `T` with no number bound; 25 of them are bounded by `Comparable` and closed by it, with no message.
- **All 17 texts are right at a union.** Each was run on v1.13.2 at `Int` beside `String`, `Int` beside `Float64` and `Float64` beside `missing`: 51 calls, 51 values (`logs/refused.log`). So each refusal is false. What is missing is a statement of what Base does.

Fifteen drawn at random (seed 1036, `logs/count.txt`):

| Drawn | The body | The message, cut | Would its author understand it? | What they write |
|---|---|---|---|---|
| any215, any254, Shape254 | `Dict{K,String}(k => string(v) for (k, v) in d)`, `Dict{T,Int}(y => i for …)` | nothing states at which types `Dict{Union{Opaque{40001}, Opaque{60001}}, Int64}(::Base.Generator{…})` calls `#f##0#f##1`; write its loop | not why: they wrote no union. The advice helps | the loop, 4 lines; or the annotation |
| any289, any316, any347, Shape347 | `Dict(x => y for (x, y) in zip(v, w))`, `Dict(x => 1 for x in b)` | the same | the same | the same |
| Shape271, Shape272, Shape278 | `[(x, y) for x in v for y in w]`, `sum(1 for x in v for y in w)` | nothing states at which types `collect(::Flatten{…})` calls … | no | two loops |
| any507 | `any(z -> z == x, map(identity, v))` | nothing states at which types `any(…)` calls … | no | the loop |
| any39, Shape39 | `return (a = v[1], b = length(v))` | nothing states what `convert(::Type{@NamedTuple{a::Union{…}, b::Int64}}, …)` returns; write `@assume` | no: they wrote no `convert` | `NamedTuple{(:a, :b),Tuple{T,Int}}((v[1], length(v)))`, or the annotation |
| any338 | `return Some(v[1])` | nothing states what `convert(::Type{Some{Union{…}}}, …)` returns | no | `Some{T}(v[1])`, or the annotation |
| any336 | `replace(v, x => y)` | nothing states what `replace(::Vector{Union{…}}, ::Pair{…})` returns | partly | `T[isequal(z, x) ? y : z for z in v]`, or the annotation |

- **Each kind has a spelling that passes with `T` open:** the loop into `Dict{T,Int}()`, `Some{T}(…)`, the typed named tuple, the comprehension in place of `replace`; each was asked again (`logs/rewritten.log`). So the annotation is not the only way out, and not the better one: it would lose right calls.
- **Could a declaration in Base's rows let it pass?** For 8 of the 30 yes, tried: one row each for `convert` to `Some`, `convert` to the named tuple, `replace` with a pair below `T`, `vcat` of a vector below `T` (`rows.jl`, `logs/rows.log`).
- For the other 22 no row of today's kind helps. They hand Base a generator or a function, and a row says what a call returns, not at which types it calls what it is given. That needs a new kind of statement, or the check reading Base's loop at two types as it does at one.

**The check's time** with `T` read open where S leaves it open: 68.5 s against 64.5 s over the twelve modules, **6 % more** (least of three rounds, a process each; 121 entries read open; the same passes). ODECore 29.4 s against 26.2 s (`logs/times.log`).

## Part 4: how often does a trait grow?

Each commit against its parent, in the histories of TraitWorld, Base's `declared.jl` and `option.jl`, the four ports and `comp/typed` (`growth.py`, `logs/growth.log`).

| | Commits | Traits | Commits that add an operation to an existing trait | of these, one with `Self` twice or at the type |
|---|---|---|---|---|
| TraitWorld | 493 | 14 | 3 | 1 |
| Base | 53 | 9 | 14 | 3 |
| The four ports | 165 | 41 | 28 | 0 |

- **Once in 45 additions a trait got its first such operation:** `Bounded`, 2026-12-24 (`typemin(::Type{Self})`). Under O it would have closed every open `T<:Bounded` that day. At today's heads no method of the library or the ports has a variable bounded by it. (`typemin(a)::Self` was there before, and the model's O counts a plain result `Self`; then it is none of 45.)
- Every other trait that got one (`IntegerLike`, `FloatLike`, `Additive`, `Arithmetic`) had one already.
- So in these histories S's extra line protected nobody. **The evidence is weak:** eight weeks, one project, number traits written with their operators at once. It does not show how a trait of a package with users grows.

## Part 5: what a script's author sees

Today's text was printed by Julia (`logs/messages.log`); its second sentence is the one Julia uses where no method applies. The proposals are text only.

1. `sorted(Union{Int,Float64}[3, 1.5])`, under C', Ci, S and O
   - Today: ``MethodError: no method matching sorted(::Vector{Union{Float64, Int64}})`` … ``Closest candidates are: sorted(::Vector{T}; rev) where T<:Comparable``
   - Proposal: ``sorted(::Vector{T}) where T<:Comparable takes a column of one type: Comparable compares two values of the same type.``
     ``This column holds Float64 and Int64. Write sorted(Float64.(v)).``
2. `sorted(Union{Int,String}[3, "a"])`, the same rules
   - Today: ``MethodError: no method matching sorted(::Vector{Union{Int64, String}})`` …
   - Proposal: ``sorted(::Vector{T}) where T<:Comparable takes a column of one type: Comparable compares two values of the same type.``
     ``This column holds Int64 and String, which have no common order. Write sorted(string.(v)), or sort by a key.``
3. `mean(Union{Float32,Float64}[3f0, 1.5])`, the same rules
   - Today: ``MethodError: no method matching mean(::Vector{Union{Float32, Float64}})`` … ``mean(::Vector{T}) where T<:FloatLike``
   - Proposal: ``mean(::Vector{T}) where T<:FloatLike takes a column of one type: FloatLike adds two values of the same type.``
     ``This column holds Float32 and Float64. Write mean(Float64.(v)).``
4. `order(v)` at boxes of `Comparable`, the same rules
   - Today: ``MethodError: no method matching order(::Vector{Dynamic{Comparable}})`` …
   - Proposal: ``order(::Vector{T}) where T<:Comparable takes values of one type, and boxes of Comparable may hold different ones.``
     ``Take the values out first, at their type: order([x[]::Float64 for x in v]).`` (The short way to open a box is to be chosen; today it is `getfield(x, :object)`.)
5. `counts([1.0, missing])`, under C' only
   - Today: ``MethodError: no method matching counts(::Vector{Union{Missing, Float64}})`` … ``counts(::Iterable{T}) where T``
   - Proposal: ``counts(::Iterable{T}) where T takes values of one type; its T has a name and is not opened.``
     ``This column holds Float64 and missing. Write counts(convert(Vector{Option{Float64}}, v)).``

In all five today's text lists a candidate that seems to fit and does not say why it does not. That is the worst part for a script's author, and it is the same under every rule but today's and B'.

## Part 6: upstream's 22 names

By reading the first lines of each (`implementation/ucount/logs/sample_pkg.txt`). "Bound" is the one I think a port would write.

| Name | The call's `T` | Bound | S | O | C' as written |
|---|---|---|---|---|---|
| `CSV._stringvector`, `DataStrings.StringVector` (2), its `getindex`, its `copy` | `Union{Missing,DataString}` | none | in | in | no |
| `DataAPI.defaultarray`, `DataFrames.similar_missing`, `copyto_widen!`, `Missings.disallowmissing`, `StatsBase.radixsort_safe` | `Union{Missing,X}` | none | in | in | no |
| `Makie.observable_type`, `Observables.Observable` (2 names) | a union of attribute types | none | in | in | no |
| `DataFrames.hashrows_col!`, `PooledArrays.PooledArray` (2), `StatsBase._addcounts!` (2 names), `addcounts_dict!`, `rle` | `Union{Nothing,String}`, `Union{Missing,X}` | `Hashable` | in | in if `isequal` is wide, **else no** | no |
| `DataFrames.groupreduce_init`, `StatsBase.summarystats` | `Union{Missing,Int64}`, `Union{Missing,Float64}` | `{<:Union{Missing,T}} where {T<:Arithmetic}`, `T<:FloatLike` | in | in | in, so written |
| **let in** | | | **22** | **22 or 15** | **0 as upstream writes them** |

- The last two calculate with the value. With the gap inside the variable (`T<:Union{Missing,FloatLike}`) the body needs one type, and S and O refuse the call.
- C' would take a call where the port writes `Option{T}` or a pattern such as `Vector{<:Union{Missing,T}}`, or the word to open.

## Found on the way

- **1372** The option `unions = true` passes over a call with keywords: `topk` calls `sorted(v; rev = true)`, and the option says that it takes a union (`logs/check-first.txt`). `rules.jl` corrects it. In the twelve modules it changes no count.
- **1373** A member is not asked for an operation's wide argument. `@trait P begin less(a::P, b::Any)::Bool end` admits `Int` with only `less(::Int, ::Int)`, the package loads under `@enforce_fully_typed`, and its checked `f(1)` raises (`logs/wide.log`, W1). The same with `b::Real` (W7, loads). With `b::P` the member is refused, as it should be.
- **1374** Nothing can state "ordered among the numbers" (part 2).
- **1375** `Option{Float64}` is a `Comparable`, and `minimum(v)` of such a column passes the check and raises: `min` of two `Option`s throws on purpose (`logs/table-first.txt`, `logs/script.log`).
- **1376** `sort(v)` in a checked caller at `Vector{Union{Int,String}}` passes the shipped check and raises (`logs/direct.log`, d3). Through another package's method the same is refused (c3).
- **1377** In `v::Vector{<:Union{Missing,T}}` Julia's matching gives `T` no value. A rule that says "`T` is one type" has to ask whether one type lets the call in. `rules.jl` tries the types the column is made of. The model has no such signature.

## What this does not show

- `Groups` was written by an agent that knows the design, and the columns were chosen, not sampled. The counts weigh each call alike; a script sorts numbers more often than boxes. One column, `Union{Float32,Float64}`, was added after the first run, since without it no rule lost a `mean`.
- S, O, Ci and C' are not built. `rules.jl` models them. A caller that knows only `x::X` and hands it to a one-type `T` is refused under S and O; I did not count how often that happens in the modules.
- "Right at a union" in part 3 is the option's answer, corrected for 1372. It reads two types, not three (1357).
- Part 6 is a reading, not a port.

## Choices (mine)

- S and O are counted with the bound read at the struct, in the main table. The other reading stands beside it in part 3.
- In the main table C' is the form in which a container stays a member of its trait if its methods take the union. The strict form loses more.
- The fifteen programs were drawn from the 30 that are refused under S and O, not from all that need one type: the others get no message.
- v1.13.2 has no `Option` and no trait. The judge has `Union{Missing,Float64}` and an abstract type there.

## To run

`tools-local/onnode.sh -c 16 -m 64G -- bash prep.sh` once. Then, each through `onnode.sh`: `cases.sh`; `PLAINRUN=1 one.sh plain.jl`; `one.sh table.jl first/src/Groups.jl logs/plain.log [variant]` and `python3 -I table.py <log> full`; `one.sh check1.jl <file> [variant]`; `one.sh script.jl | messages.jl | wide.jl | direct.jl | rows.jl | rewritten.jl`; `PLAINRUN=1 one.sh refused.jl`; `count.sh` and `python3 -I count.py <dir> 1036 15`; `times.sh` after `count.sh`; `growth.py`.
