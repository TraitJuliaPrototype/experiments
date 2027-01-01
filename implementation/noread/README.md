# noread (E-1016): a package's check rests on what is declared

**The rule.** A package's check answers a call by one of three:
- at an open value: a declaration, a builtin's meaning, or the module's own code;
- at known types: the build's question;
- otherwise the call is refused at its line, and the message says what to write.

Julia's code is read at an open value nowhere. So a pass rests on nothing that another fully typed package changes by a method at its own type.

**Base of the comparison ("before"):** julia `next` 6ae09a5637, TraitWorld `unified` 4a29fc0, TraitTables 0d513fd. **Built:** julia `noread` @@J, TraitWorld `noread` @@TW, TraitTables `noread` 4b1bfad. TraitDifferentialEquations aecc5dc, TraitCSV 932bb3f and TraitMakie 4afcfe0 are unchanged.

**State (2027-01-01, taken over):** ODECore's two entries are repaired (TraitWorld 0cfc82a), the gates n239, n253, n257, n260, n261, n290, n293, n297, n395, n396 are settled. Open: the measurements on the final heads (the `@@` below), the random programs of `edge`, `drops`, `late`, `cycle`, the nine oracles.

# Results

| Condition of the brief | Result | Logs |
|---|---|---|
| No right entry of the twelve modules is lost | **Met.** 651 of 657 pass, as before; the same in each module. Without reading, 635 passed before | `logs/times.log`, `logs/passes/`; `passes.sh` |
| Lines added to packages | 2 changed and 1 added in TraitTables, 5 changed and 1 added in `comp`'s SortedMaps, 1 shorter in `comp`'s RingBuffers. See "The 22 entries" | the diffs |
| **Lines deleted** | TraitWorld `src/`: @@LINES. Julia: @@JLINES | `git diff` |
| The holes of `override.sh` | @@HOLES | `logs/engrev/override-run`; `holes.py` |
| Random programs: no new wrong one passes | @@WRONG | `logs/engrev/gen`, `logs/engrev-own/gen`; `gens.py` |
| Random programs: right ones refused, by call | @@RIGHT. See "What is refused now" | the same |
| 427 single operations | @@TABLE | `logs/engrev/table-on`, `lost.py` |
| The messages of a first package | Each names its line and one thing to write. See "The messages" | `logs/messages.log` |
| Time of each package's check | @@TIMES | `logs/times.log`; `times.sh` |
| `using TraitWorld` | @@LOAD | `logs/load.log`; `load.sh` |
| The rows hold for Julia's methods and upstream's | @@CENSUS | `logs/census-base.log`; gate n86 |
| Plain code as fast | @@PLAIN | `logs/plaincount.log`; `plaincount.sh` |
| The nine oracles | @@ORACLES | `../oracle-runs/noread/summary.md` |
| New gates | n395 to n398 | `../gates/` |

# What went

- **The reading** (`read_call`, `readable`, `read_arm!`, `OpenCall`, the depth and arm limits, what a read frame noted): 58 functions and constants of `bounds.jl`.
- **The `lacks`** of a read call, and their second check at the caller (`note_lacks!`, `lacks_through!`, `say_lacks!`).
- **`read_again!`:** a frame read a second time when an answer it used had changed.
- **Rule 14's residual,** and its words "given N calls read from Julia's code".
- **Rule 19's net,** all of it (`check_added_behaviour`, `AddedBehaviour`, `AddedBehaviourError`, the residuals kept in an image, `JULIA_TW_SECOND_NET`): 275 lines of `composing.jl`. It asked again what a pass read from Julia's code. Nothing is left to ask. A package's image is smaller by it, and a load does no such work.
- **The kept questions** that are lookups of Julia's functions at open types.

# What stayed, and why

- **Reading the module's own function** (`read_own!`). It is the module's code: the third answer of the rule.
- **`lacks_at` and the `:lacks` of `bounds_builds.jl`.** A build's question at known types says there what a value of a box may lack. This is no code of Julia's at an open value.
- **What the code an owner is given runs** (`reach_of`, `given_code`). It is asked at known types.
- **`collected`'s one question of Julia:** what a comprehension's array is made of where it has no item. Julia's inference decides this by the language's own rule, and the code asked is the module's.
- **Residuals of three other kinds:** an `@assume`; another package's own check; Base's declaration that every type under an abstract one is a member.

# What is in its place

**In the library** (`rows.jl`, +238 lines): what Base's functions make of a container's items, a function in one table each. They ask the calls that Base's function makes, one after the other, each as any other call at an open value: `maximum(v)` asks `isless(T, T)`, `map(f, v)` asks `f(T)`, `v == w` asks `==` of the items. A table's line is no reading: it says what the function means. The test below shows where a line is more than a declaration.

**In Base** (`base/declared.jl`): rows for text (`string`, `join`, `lpad`, `*`, `parse`), for containers (`collect`, `keys`, `pairs`, `unique`, `copy`, `Dict(pairs)`, any `AbstractDict`), for tests, and for the order's functions (`max`, `sort`, `maximum`, `cmp`). A row says the result. **A method of another package is held to it:** a fully typed package whose `maximum(::Vector{Mine})` states nothing is refused (gate n398).

**In the compiler,** two repairs of a declared result at a call's types (`declared_result_at`):
- a union result is narrowed member by member. So `z = iterate([x, x]); z === nothing ? … : z[1]` passes. Before, it was refused falsely (1192);
- a variable bounded by another variable is that one's bound.

# The 22 entries that did not pass without reading

16 of them passed by the reading, 6 did not pass at all. Without reading:

| Entries | The call | What answers it now | Lines in the package |
|---|---|---|---|
| RingBuffers `copy`, `pop!`, `pushfirst!`; SortedMaps `countmap`, `mergewith!`, `pop!` | Base's fallback for a container of one's own (`lastindex(v)`, `eachindex(v)`, `isempty(d)`, `get!(d, k, x)`) | `by_shape` in `rows.jl`: Base's method asks the container's own `size`, `getindex`, `iterate`; rows at `AbstractDict{K,V}` | 0 |
| RingBuffers `show`; SortedMaps `show`; ODECore's two `show` | `join(io, v, ", ")`, `IOContext(io, …)` | rows of Base's | 1 `@assume` less |
| Uncertain `hypot`, two `parse` | `typemax(T)`, `tryparse(T, s)` | rows of Base's | 0 |
| TableCore `summarize`, `typetext` | `&` of tests, `nonmissingtype(T)` | rows of Base's | 0 |
| TableCore `takecomplete` | `convert(Vector{E}, v)` at a column of any items | an `@assume` in a function of one's own | 1 changed, 1 added |
| Lab 1, SortedMaps 2, TextTables 2, ODECore 1 | as before: not Julia's code | refused as before | 0 |

Three calls of entries that passed otherwise are stated too, since they pass no order's function at a type with no order:
- TableCore `sortperm_col`: `@assume sortperm(v)::Vector{Int}` (1 changed). A column's cells are compared by `isless`, and no bound says so.
- SortedMaps `searchsortedfirst`, `searchsortedlast` at keys with no order: two functions, `place` and `upto`, each an `@assume` (5 lines changed, 1 added).

# The holes that are left

`override.sh`: a package A passes. A second fully typed package B passes too, and adds a method at its own type to a function that A calls, with another result. Then A's function is called at B's type. A hole: it raises, and a third package C that makes the call passes.

@@HOLETEXT

# What is refused now, and passed before

@@REFUSED

# The messages

As a user of a first package reads them (`logs/messages.log`).

@@MESSAGES

# Findings

Ready for the findings list.

- **1190** A value at a trait's box, or typed by its set, was answered by Julia's code at the box: `something(x, 2)::T` at `x::T where {T<:Base.Equatable}` passed, and at `Nothing` gives 2 for a `T`. Repaired: the value is open (gate n395).
- **1191** `something(findfirst(…), 0)::Int` was refused where the union came from a declaration. Repaired (`by_parts`; gate n396).
- **1192** A declared result that is a union was not narrowed member by member at a call's types, so `z === nothing ? … : z[1]` on `iterate([x, x])` was refused. Repaired in `declared_result_at` (gate n396).
- **1193** `declared_result_at` gave a bare variable where a row's result is a variable bounded by another, and raised a `TypeError`. Repaired: its bound (gate n86).
- **1194** Open. The holes that are left are of two kinds (see "The holes that are left"). Proposal: (a) a method of another package's at a function that the library's tables answer (`foldl`, `reduce`, `sum`, `minimum(f, v)`, `argmax(f, v)`) is held to the table's answer when its module is checked, as a method at a row is; (b) for `getproperty`, `setproperty!` and `propertynames` the name of the first argument's type says who owns the method, not its parameters.
- **1195** Open, and older. The question of a build at known types takes the conversion of an `Any` to the declared result. So C passes in 19 cases of the override test, and the program raises.
- **1196** Open. `Comparable` does not state `<`. `x < y` and `clamp` are refused at it, with a message that names `isless` and the two number traits. Proposal: `Comparable` states `<` as `isless` does, or the refusal stands as it is.
- **1197** `sum`, `prod` and `cumsum` at `IntegerLike` or `Arithmetic` were typed as the item's type, though a sum of small integers is an `Int`. A wrong pass. Repaired: refused, and the message names `foldl(+, …)`, `accumulate(+, …)` or the bound `FloatLike` (gate n396).
- **1198** Open. A test by `==` at `Comparable` gives no `Bool`, as `Comparable` does not bring `Base.Equatable`. `count(==(x), v)` is refused, with a message that names `isequal`. Proposal: `Comparable` extends `Base.Equatable`.
- **1199** `substitute` left a stand-in in the bound of a variable of a result. A right program was refused with "a statement typed outside the engine's rules". Repaired (gate n395).

Deviations: none new. C-331 to C-333 and T-289 to T-291 are free.

# Changed expectations

| Test | Before | Now | Why |
|---|---|---|---|
| n93, n95 | rule 19's net at a load | deleted | The net is gone. What they guarded, a later method that changes a passed function, is n397's |
| n376 | "given N calls read from Julia's code" | deleted | No such residual |
| n83 rule 9, rule 16, P1 | "left to dispatch" | "no method for some type of the call" | An abstract value at Julia's function is open. The words name the call and the bound |
| n83 rule 14 | "undeclared function at an open value" | "undeclared: nothing states what …" | The one message of the rule |
| n83 line 96 | `read from` in the note | its absence | No such residual |
| n86's list | Base's methods wider than their row | 94 more, 2 fewer | The check of Base's methods against the rows reads no Julia code at the rows' variables, so more of them are "wider". Each new row is met by a call at values instead (gate n86, last part) |
| n86 `copy` | rows for `Array` alone | for `Dict` and `Set` too | New rows |
| n86's partial declarations | five functions | `delete!` too | The row for any `AbstractDict` |
| `engrev/override.jl` | calls the net | calls it where it exists | The net is gone |

# Choices of this stage (mine)

- **A value of a trait's box, of a type typed by its set, or of an abstract type is an open value.** Julia's code took the box for the value: `something(x, 2)::T` at `x::T where {T<:Equatable}` passed, and at `Nothing` returned 2 for a `T`.
- **A constructor of Julia's makes one of its type.** `Vector{T}(undef, n)` is a `Vector{T}`: by its name, with no row for each.
- **`clamp` asks `<`,** as it does. `Comparable` does not state `<`. So `clamp` at `Comparable` is refused; the message names the bound that states it.
- **Rule 19's net is deleted whole,** not kept for the other residuals: none of them is changed by a later method.
- **A result nobody states is told once:** what follows from it in the same function is not said again.
- **No row for `argmax(f, v)`, `foldl`, `reduce`, `sum`, `prod`:** their results follow from the code given, or widen. The library's tables answer them.
- **Rows left out:** `startswith`, `occursin`, `textwidth`, `strip` at open strings. No program of the counts makes them.

# My doubts about the rule

- **The tables of `rows.jl` are a second statement of what Base does,** written by hand. A change of Base's makes one wrong, and no gate reads both. Gate n396 and the random programs compare them at values; that finds a wrong line only where a program meets it. Rows with a condition ("`maximum` asks `isless`") declared in Base beside the function would be the principled home.
- **The rule moves work to the user where `T` has no bound.** Most of the new refusals are right ones: the program worked at the types it was tried at, and not at every `T`. But a user reads "nothing states what `something(::T, ::T)` returns" without learning that `Nothing` and `Some` are why.
- **`@assume` is the easy answer to every such message.** The packages have 3 more than before. A package written in haste would have many, and the note "given N assumptions" is all that shows it.
- **A row holds fully typed packages only.** A plain package's method outside a row is not refused; the build's question finds it at known types (the 18 of the census are of this kind).

# How to run

`common.sh` names the trees. Each script says its command. `A=own` runs the head before, `A=noread` the stage.
- `passes.sh`, `times.sh`: the entries of the twelve modules, and the time.
- `engrev.sh table|gen|override`: the programs of `../engrev/` on these trees. `lost.py`, `gens.py`, `holes.py` read them.
- `census-base.sh`: Base's rows against upstream's packages. `plaincount.sh`: plain code. `load.sh`: the load.
