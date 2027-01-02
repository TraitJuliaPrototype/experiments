# open (E-1034): what the package check reads an open value at, and how many methods need one type

**The question.** The check reads a method once and answers for every type its callers may use. So what it reads an open value *at* must hold for every such value. Two answers were wrong (findings 1310, 1311), in programs with no union and no box at hand.

| | Base of the comparison ("before", `A=merged`) | Built (`A=open`, branch `open`) |
|---|---|---|
| TraitWorld | ec2d7dd | e790344. Before the repairs that the review asked for: a4800b6 |
| experiments | d0a4259a3 | this one |
| julia | c871c0bf98 | the same: no change was needed |
| the ports | the merged heads | the same |

One line changed in a package: `@assume isempty(xs)` in `comp`'s Uncertain (finding 1341).

# The rules, before and after

**1310: a variable bounded by a union.** Before, `T <: Union{Int,Float64}` was read at the union itself. That is a type which neither of the two calls has.

```julia
g(v::Vector{T}, x::T)::Int where {T} = length(v)
f(v::Vector{T})::Int where {T<:Union{Int,Float64}} = g(v, 1)     # passed, and raises at [1.5]
```

Now the method is read once for each part of the union, and passes if each reading does. The message names the part (`at T = Float64`). Gate n450.
- *Chosen over a stand-in under the union.* A stand-in would have to be split at every call that has a method for each part, so it refuses more: `g(v.a)` with one `g` for `M` and one for `S`. Reading each part is exact, as the parts are closed types.
- It also lets through right programs that were refused: `f(x::T)::T where {T<:Union{M,S}} = x`. In the comparison with the model below, the 89 refusals of this kind are gone.
- The same holds for a union in a family written bare (`Vector{<:Union{Int,String}}`), and for the bound of a struct's or a trait's parameter.
- The union itself is not read: that is the question of the count (a `T` bound to several types).

**1311: a value known by its trait.** Before, `x::X` was read at the trait's box, `Dynamic{X}`, and the box was taken for the value's type.

```julia
g(x::T, y::T)::M where {T} = M()
f(x::X, y::X)::M = g(x, y)               # passed, and raises at two members
g(x::Dynamic{X})::M = M();  f(x::X)::M = g(x)      # the same: a member is no box
```

Now each `x::X` is a value of a type of its own under the trait: a stand-in, as a named `T <: X` already was. Two arguments, two fields, two reads of a place are two stand-ins. Gate n451.
- What names a box is read at one: `x::Dynamic{X}`, `Dynamic{X}(x)`.
- **A function (`f::Callable{A,R}`) stays at its box,** as the library does keep functions in their boxes or wrappers, and code may ask for that. **So 1311 stays for functions:** with `Callable{A,R}` for `X` both programs above still pass, and raise (1338). An intersection (`x::All{X,Y}`) is read at the set itself, as no stand-in stands under two traits (1339, T-200).
- The trait's own module may define another's function at the trait: `Base.copy(x::X)::Int`. Its result answers at a stand-in too. A member's own method is held to it already (892).

**What fell to the same two rules:**

| Finding | Smallest program | What is asked now | Gate |
|---|---|---|---|
| 1314 | `g(x::T)::T where {T} = x` beside `g(x::Union{M,S})::Union{M,S} = M()` | A narrower method's result, at each part of its unions, against every signature of the module that holds it | n452 |
| 1319 | `f(x::M, y::T)`, `f(x::T, y::M)`, called as `f(x, y)` at `y::M` | Two methods that tie, one of them the module's own, and that no third settles. Asked once, at the module's end (1348, below) | n453, n457 |
| 1312 | `f(x::M)::Dynamic{X} = x` with `M` not in `X` | A box of `X` is made of a value known to be in `X`, or by a conversion that the package wrote | n454 |

**1313 did not fall to them.** `@implement X Vec{T} where {T}` with no method of `op` is taken, and `f(x::T) where {T<:X} = op(x)` raises at a `Vec`. The rule that is missing: a family's membership is asked only at its first use, so the check of the package that writes it says nothing. Left as it is (1346).

Of 1317, the program `f(x::T)::T where {T<:Union{M,S}} = x` passes now; `Vec(x, x)` at `x::Vec{T}` does not yet.

**Found on the way, and repaired:** `sort(v)` and `maximum(v)` at `Vector{Tuple{T,Union{Int,String}}}` passed by Base's row alone, on the base too, and raise (`isless(1, "a")`). Items of several types, and tuples that hold one, are now asked as they are (1340, gate n456).

## The repairs after the review

The review ([REVIEW.md](REVIEW.md)) found the rule right and the code short of its lines 4 and 5 in five places. Each is repaired at the rule. On a4800b6 the gates n452, n454, n457, n458 and n459 fail (`logs/gates-a4800b6.log`); now all ten pass (`logs/gates-open.log`).

| Finding | Smallest program | The rule now | Gate | Lines of `src/` |
|---|---|---|---|---|
| 1348 | `Base.:+(x::M, y::X)::M`, `Base.:+(x::X, y::M)::M`: `M() + M()` is ambiguous | **The methods of one function are asked in pairs, once, at the module's end** (`tie_faults`). See below | n457 | `tie_faults`, 32 with its comment; `own_tie` and its use at the calls, 21 fewer. 1360: 16 more, 8 fewer |
| 1349 | `Base.length(x::X)::Int = 1`, `Base.length(x::M) = "a"` | A narrower method of another's function gives the result of the package's own wider one too, where they meet | n452 | 10 more, 8 fewer |
| 1350 | `f(x::X)::M = op(Vec{X}(x, x))`, `Vec` no member | A call is open only where its *types* name a stand-in. Every other call is settled by a method, as any closed call | n459 | 1 more, 2 fewer |
| 1351 | `f(x::T, d::Vector{U})::U where {U,T<:Union{Nothing,U}} = x === nothing ? d[1] : x`: a stack overflow | A part that is another variable is read as `T <: U` is: a type of its own under `U` | n458 | 10 more, 2 fewer |
| 1352 | `f(n::Int)::Dynamic{X} = n` with the package's own `Base.convert(::Type{Dynamic{X}}, n::Int)` | A conversion that packages' methods alone take counts as one | n454 | 4 more, 2 fewer |

**The pairs (1348).**
- Asked are two methods of one function, whosever it is, of which at least one is the module's: the module's among themselves, and each with Julia's.
- Refused is a pair where both take some type, neither is narrower, and no method settles it: no single one, and no one at each part of the unions. The message stands at the later method's line, as rule 17: `isless(::M, ::Any) (…:4): ambiguous with isless(::Any, ::Missing) (missing.jl:71) at isless(::M, ::Missing): neither is narrower, and no method settles it`, and what to write.
- A method defined in a session after the module's end is asked in the same way, and withdrawn.
- **The tie at a call is gone,** and with it the silent cap of 60 methods. No caller needs a question.
- No tie, and why:
  - at a type that two traits would share and none does now. `g(x::X)` beside `g(y::Y)` stands, and so do `g(v::Vector{<:X})` and `g(v::Vector{<:Y})`. The membership that makes the tie is told so at its declaration (1363);
  - at a call of no arguments: `g(::Int...)` beside `g(::String...)`. `g()` is the same call wherever it is written, and is asked there;
  - of Julia's untyped default constructor, which nobody wrote: `struct R <: Real; v::Int; end` beside `(::Type{T})(x::T) where {T<:Number}`. Its callers are asked, as in rule 5;
  - of two packages where they meet: rule 17 names that, and whoever loads both may settle it.
- **Which types two traits share was asked too narrowly,** by the library's own question for rule 10: a family in both (`@implement X Vec{T} where {T}`) was not counted (1360). Seed 21 showed it, program 2761. It is asked of the members as declared now, and inside lists, families and tuples too.
- *What it costs.* In the twelve modules nothing is refused. They hold one pair at a type that nobody has: TextTables' `table(::All{Keyed,Reiterable})` beside `table(::Indexable)`. The question takes 7 to 18 ms a module (`logs/pairs.log`). In the 868 usual programs nothing is lost. The review's programs lose one: `length(::X)`, `length(::Y)` and a type in both, which nothing calls. `length(M())` raises there.
- *With Julia's methods* it refuses `Base.isless(x::M, y)`, `Base.:(==)(x::M, y)` (at `missing` and a `WeakRef`), `Base.convert(::Type{M}, x)` (at an `M`). Each raises in plain Julia, and Aqua's test of ambiguities looks for the same (1362). What packages usually write passes: `show` twice, `==`, `isless` and `hash` of a type with itself, a number type with `+`, `convert` and `promote_rule`, a vector type, `a * x` beside `x * a`.

**A part that is another variable (1351).** The narrowing after `x === nothing` comes out as it does for `T <: U`, so the default for `nothing` and the push unless `nothing` pass. Refused are two programs that the review counts as right, `f(x::T, z::U)::U where {U, T<:Union{Nothing,U}} = x === nothing ? z : x` and a column with `missing` of that form. They are not right: at `f(2.0, 1)` Julia leaves `U` undefined (1361). Written `x::Union{Nothing,U}` both pass. A struct with a parameter of this kind is refused, as on ec2d7dd (1359).

**The option's machinery** (`unions = true`) stands behind one switch, `TWO`, which the option alone sets. The twins and their four places are in `bounds_unions.jl`; the main path keeps five conditions of the form `TWO[] &&`.

**The size in all:** 135 lines more and 82 fewer in `src/`. Of them 48 moved to the option's file.

# The conditions of the brief

All on TraitWorld e790344 and julia c871c0bf98, unless the log's first line says otherwise.

| Condition | Result | Log |
|---|---|---|
| The twelve modules: 651 of 657 entries | **Met.** 651 of 657, the same entries as before: none lost, none gained | `logs/passes-merged/`, `logs/passes-open/`; `entries.py` |
| The usual programs: no right one lost without a line | **Met.** At any `T` 435 of 547 pass, 436 before. At `T <: Shape` 256 of 321, as before. The one lost is wrong: see "What is refused now". The repairs changed none | `logs/programs.log`, `logs/lost.log`; `logs/programs-repairs.log` (a4800b6 and now) |
| The review's 12 files, 387 programs: no wrong pass that a4800b6 does not have, and kinds A and B gone | **Met.** 22 wrong passes, 44 on a4800b6. All 18 of kind A and all 4 of kind B are gone, none is new. Left are 13 over closed unions (1355), 6 over functions (1338), and the review's three single ones | `logs/cases-open/`, its `compared` |
| The model against the check: the wrong passes of 1310 and 1311 are gone | **Met** (a4800b6). 2880 random programs, seed 8. Methods that the model refuses and the check passes: 31 before, 7 now. Of these "a result at a box" 23 before, 1 now. The model has no functions as values: for those 1311 is not gone (1338) | `logs/formal-merged/seed8.log`, `logs/formal-open/seed8.log`, `logs/formal-diff.log` |
| No new kind of wrong pass | **Met.** The 7 left: a method that calls itself without end, and a test `x isa S` with `S` not in the trait now, which is asked again when `S` joins. One of the 7 was not there before (8.782), and is of the second sort. Beside the methods: 3 pairs of methods, 5 before, and one membership, 1313's | the same; `logs/formal-*/differ.log` has the cases by hand |
| The same after the repairs, at a new seed and at the review's | **Met.** Seed 21: 7 methods of 10,645. Two never return, three are a test `x isa S` with `S` not in the trait now, and two are refused all the same, at the module's end, for a tie. Seed 11: 9 of 10,536. Four never return, four are such tests, and at one the model is imprecise (`One{Y}(x).a`, the review). The review's program 950 (1350) is refused now. 11.1180 is new among the nine: it never returns, and a4800b6 refused it for a tie at a type that nobody has. Of the pairs of two methods' results that the model refuses, 1 and 3 are taken. 52 and 47 programs are refused at the module's end for a tie, and one more has a tie that the model does not see (21.1608, as 8.2133) | `logs/formal-open/seed21.log`, `seed11.log` |
| The check's time within a tenth | **Met in all:** 67.2 s, 67.2 s before (least of three rounds, by turns on one node). Two packages are over in this run, SortedMaps 2.9 s for 2.5 s and TextTables 3.1 s for 2.8 s. On a4800b6 they were not, and the pairs take 9 ms in each: I read it as noise. RingBuffers 1.7 s for 1.6 s | `logs/times.log`, `logs/pairs.log` |
| The nine oracles | **No failure that the stage brings** (a4800b6). corpus 479 of 484 (the 5 known), lib 29 of 29, gates 377 of 379, `suites`, `base` and `scan` 2 known each, `sagc` and `mbuilds` clean, `record` 488 known, the same lines as merge6. Of the gates, n130 is known. n155 failed once: see 1347 | `../oracle-runs/open/` |
| The oracles that the repairs can touch | **No failure.** corpus 479 of 484 (the same 5), gates 381 of 382 (n130), lib 29 of 29, `suites` and `base` 2 known each, `mbuilds` clean, `record` the same 488 lines. `test/ties.jl` was changed: a checked module may no longer leave a tie of its own | `../oracle-runs/openfix/` |
| A gate for each rule, failing on the base | **Met.** n450 to n454 and n456 fail on ec2d7dd. n455 is the option's, which the base does not have | `logs/gates.log` |
| A gate for each repair, failing on a4800b6 | **Met.** n452, n454, n457, n458, n459 | `logs/gates-a4800b6.log`, `logs/gates-open.log` |

More that the model's comparison shows: right methods that the check refuses are 425 now, 553 before. Most of those left (262) are `Vec(x, x)` at `x::Vec{T}`, finding 1317's kind, which this stage does not touch.

Gates changed by the stage: n82 and n395 (the stand-in and a message of the new rule), n86 (two conversions of CHOLMOD leave its list, as each part of their unions is read), n170's list of questions. By the repairs: n452 and n454 have more cases, and n170's list the four of `tie_faults`.

# What is refused now, and passed before

- **One usual program of 547,** and it is wrong: `f(x::Shape, y::Shape)::Tuple{Shape,Shape} = minmax(x, y)`. It raises at every pair of members that has no `isless` (`logs/lost.log`).
- **Six random programs with dead code.** `f(x::Dynamic{X})::Dynamic{X} = x isa M ? Vec{Any}(x, x) : x`. A box is no `M`, so the first branch never runs, and a box made in it is refused (1342). These are right programs lost: the check reads the branch as if it could run. A test that is never true is a slip, and the message points at its line.
- **One random program whose tie the model does not see** (8.2133 in `logs/formal-diff.log`): the build is right. And one that calls a method that is itself refused (8.272).
- `g(x, x)` at `x::All{X,Y}` with `g(::T, ::T)`: refused before and now (1339).
- **Two methods that tie, though nothing calls them** (1348): what that costs stands with the repairs, above.

# The count: which methods need one type

**The option.** `check_fully_typed(M; unions = true)`, off as the package ships. It asks of each variable that stands inside another type (`Vector{T}`, `Type{T}`), and so may be bound to a union by a call: is the method right there?
- The variable is read as `Union{T, T_2}`: two stand-ins under its bound. So a `Vector{T}` holds values of two types, and `T` is no `DataType`.
- A call hands such a variable to another checked method only if that method is right at a union too. The answer is the largest set of variables for which all of it holds.
- Where a method is not right with all its variables at unions, they are asked one by one.
- A variable at arguments alone (`x::T, y::T`) is never a union: a call binds it to the values' one type.
- It says for each method that needs one type the line that does. `show` of the report prints them.

## What it found

`logs/unions.log` (the tables and each method), `logs/unions.tsv.gz` (each line it counts). Counted on a4800b6, and again after the repairs: each number and each method is the same. A method is one written definition: its forms with default arguments and keywords count once. Made methods (`@implement … where`) are left out.

**Most methods do not need one type.** Of the 277 methods of the twelve modules that name a variable and can be asked, 184 take a union and 93 need one type (34 %). **Most methods over numbers do:** 70 of 98 with a number bound (71 %), and 23 of 179 with none (13 %).

| Where | Name a variable | No call gives a union | Read at callers only | Take a union | Need one type | Share |
|---|---|---|---|---|---|---|
| TableCore | 7 | 0 | 0 | 7 | 0 | 0 % |
| CSVCore | 4 | 0 | 0 | 2 | 2 | 50 % |
| PlotCore | 5 | 0 | 0 | 5 | 0 | 0 % |
| TraitArrayTools | 8 | 0 | 0 | 6 | 2 | 25 % |
| ODECore | 162 | 6 | 19 | 115 | 22 | 16 % |
| Uncertain | 62 | 6 | 0 | 10 | 46 | 82 % |
| RingBuffers | 7 | 0 | 0 | 7 | 0 | 0 % |
| SortedMaps | 20 | 0 | 2 | 18 | 0 | 0 % |
| Numerics | 33 | 2 | 0 | 10 | 21 | 68 % |
| TextTables | 6 | 1 | 1 | 4 | 0 | 0 % |
| Backend, Lab | 0 | | | | | |
| **The twelve modules** | 314 | 15 | 22 | 184 | 93 | **34 %** |
| exported | 224 | 8 | 3 | 133 | 80 | 38 % |
| internal | 90 | 7 | 19 | 51 | 13 | 20 % |
| with a number bound | 115 | 9 | 8 | 28 | 70 | 71 % |
| with no number bound | 199 | 6 | 14 | 156 | 23 | 13 % |
| **The programs, any `T`** | 438 | 62 | 0 | 319 | 57 | **15 %** |
| with a number bound | 23 | 6 | 0 | 2 | 15 | 88 % |
| with no number bound | 415 | 56 | 0 | 317 | 42 | 12 % |
| **The programs, `T <: Shape`** | 296 | 20 | 0 | 263 | 13 | **5 %** |

- **What the percentages do not say** (the review, §5): 67 of the 93 stand in two packages over numbers that were written for this project, Uncertain and Numerics. Without the two the share is 14 %; in the programs it is 15 %. And 19 of the 23 "with no number bound" are over numbers all the same: their bound stands at the struct. In words: *what needs one type computes with values of `T`, or asks for `T` itself; nearly everything else takes a union.*
- *No call gives a union:* the variable stands at arguments alone. *Read at callers only:* the method does not pass by itself as shipped (an internal one may), so it is not asked.
- 177 of the 868 programs (547 and 321) are refused as shipped and not asked. A program may hold several methods.
- **The library is not counted, as there is nothing to count.** It has no module in a fully typed mode. Its trait code, `BaseTraits`, was asked all the same (`logs/unions-lib.log`): 92 of its 98 methods with a variable are made by `@trait` and `@implement`. Of the 6 written ones 2 take a union, 3 are plain code that the check refuses as shipped, and one (`retain!`) was not answered.

## At which kind of line

| Kind of line | Modules: exported | internal | Programs: any `T` | `T <: Shape` | One example | Would its author expect it? |
|---|---|---|---|---|---|---|
| An operation of the bound takes two values of one type | 29 | 5 | 34 | 0 | Numerics `predict`: `fit.intercept + fit.slope * x` | Yes. Who writes `T <: FloatLike` has one number type in mind |
| The type `T` itself is asked | 14 | 4 | 1 | 0 | CSVCore `parsecell!`: `tryparse(T, …)`; Numerics: `zero(T)` | Yes: the body names `T` as a type |
| A method or constructor with one variable is given two values | 4 | 0 | 0 | 0 | Uncertain `abs`: `Measurement(abs(a.val), a.err)` | Not from the line: the callee's signature says it. `Measurement{T}(…)` would take a union |
| A container made from one value, where one of `T` is wanted | 0 | 0 | 2 | 0 | any122: `[sum(c) for c in eachcol(m)]` as a `Vector{T}` | No |
| It calls a method that needs one type | 32 | 2 | 1 | 0 | Numerics `linefit` calls `mean` | For numbers, yes. In general only who knows the callee |
| Nothing is stated at a union | 0 | 1 | 18 | 13 | Numerics `march`: `Trajectory([t0], [u0])`, then `push!(out.u, u)` | No |
| The check does not read it | 1 | 1 | 1 | 0 | ODECore `_all_callbacks` | No: it is the check's limit |

- Of the 93, 52 show the reason in their own text (the first two kinds), 34 only by what they call.
- 67 of the 93 name a variable bounded by `FloatLike`, 3 one by ODECore's `StateNumber`.

## Is the count right?

- **By runs.** Each program was called at a union of two types under its bound, in both orders.

| The check says | a value | `MethodError` or `TypeError` | another error (a key, a bound, an `InexactError`) | no sample made |
|---|---|---|---|---|
| it takes a union | 464 | **0** | 9 | 19 |
| it needs one type | 44 | 26 | 0 | 0 |

- So "takes a union" was never wrong here. "Needs one type" is too careful in up to 44 of 70 programs. 30 of these are of the kind "nothing is stated": Base's rows and the library's tables say nothing at a generator, a `Dict(…)` or a conversion of several types (1343). 10 are sums at `Float64` and `Float32`, which Julia promotes and the bound does not promise.
- **By the model** (`logs/agree-8.log`, seed 8, a4800b6; 1528 programs that pass as shipped). The model's option `Ci` and this one agree on 2956 variables of 2971. At the other 15 this one takes a union and the model does not: methods that never return, where the model's search ends, and two boxes made of boxes. Of 2048 calls at a union that the check allows, 2041 give a value and 7 never return. None raises a `MethodError`.
- **The same after the repairs, at seed 21** (`logs/agree-21.log`, 1518 programs). The two agree on 2923 variables of 2937. The other 14 are of the two sorts above. Of 1947 calls at a union that the check allows, 1936 give a value, 7 never return and 4 raise. Those 4 hand a *box* to `Q <: X` where an operation of `X` takes `Self` twice. That is refused at the caller (traits §10.6), and has no part in unions.
- **In the modules** only 2 of the 93 are the check's own limits: `ParamIntegrator`'s constructor and `_all_callbacks` (1344).

**Ten of the 93, drawn at random** (seed 1034), judged by hand:

| Method | The body | Needs one type? |
|---|---|---|
| Numerics `linefit` | means, sums of products | yes |
| Uncertain `sin` | `abs(df) * a.err`, then `Measurement(·, ·)` | yes |
| Numerics `rk4step` (a vector) | `u[i] + half * k1[i]` in `rk4vector` | yes |
| Numerics `rk4step` (a number) | `u + half * k1` in `rk4number` | yes |
| Numerics `rk4number` | `u + half * k1` | yes |
| Uncertain `isless` | the order of two values | yes |
| Numerics `bisect` | the signs of two values, compared | yes |
| ODECore `interpolate` | sums of products in `tsit5_interp!` | yes |
| Uncertain `<=` | the order of two values | yes |
| ODECore `at` | calls `interpolate` | yes |

- All ten need one type by what their bound states: `+`, `*` and the order are stated for two values of one type. The check is too careful at none of them.
- Julia promotes `Float64 + Float32`, so a sum or an order alone gives a value at machine floats all the same. The bound does not say so, and `T <: FloatLike` holds for types of packages too. `zero(T)` raises at a union even there (gate n455).

**What this stage does not say.** Which of the options the user should take. Two facts may matter to it: three of four methods that need one type are over numbers (70 of 93); and more than a third of them show it only in what they call.

# To run

`A=open` (or `merged`) before each; on a compute node by `tools-local/onnode.sh`.

| What | Script |
|---|---|
| The depots and the two roots | `prep.sh`, `snap.sh` (a snapshot of the library, so that edits do not reach a run) |
| The twelve modules, entry by entry | `passes.sh`; `entries.py` compares two |
| The usual programs; the time | `programs.sh`; `times.sh` with `round.sh`, `one.sh` |
| The review's programs | `cases.sh`; `cases.py <before> <after>` names each that changed, and the wrong passes that stay |
| The stage's gates, each with its own exit status | `gates.sh` |
| The pairs that tie, and the time they take | `pairs.sh` |
| The model against the check | `formal.sh differ`, `formal.sh compare 8 48 60` (seeds 21 and 11 after the repairs); `formal_diff.py` compares two runs, definition by definition |
| The count | `unions.sh`, then `unions.py <dir> 1034 10`; the library's trait code with `KIND=lib N=28 LT=600` (`retain!` does not end, and is stopped) |
| The option against the model and runs | `agree.sh 8 48 60` |
| The program that is refused now, run | `lost.jl` |

# Findings

Each with its program: `findings.jl`, `logs/findings.log` (1338, 1339, 1341, 1342, 1345, 1346, 1358 to 1363).

| ID | What | State |
|---|---|---|
| 1338 | A function `f::Callable{A,R}` is still read at its box (1356 has what it would take): `same(f, g)` with `same(::T, ::T)`, and `g(f)` with `g(::Dynamic{Callable{A,R}})`, pass and raise | open |
| 1339 | `x::All{X,Y}` and `T <: All{X,Y}` are read at the set itself (T-200). `same(x, x)` at `x::All{X,Y}` is refused there, and right; at a named `T` it passes | open |
| 1340 | `sort(v)`, `maximum(v)` at `Vector{Tuple{T,Union{Int,String}}}` passed and raise | repaired, n456 |
| 1341 | At a value known by its trait nothing states `isempty` (`Iterable`), `last`, `xs[end]` (`Indexable`), `Dynamic{X}[x]` | open; one `@assume` in Uncertain |
| 1342 | A test of a box for a member, `x::Dynamic{X}`, `x isa M`, is read as if it could be true | open |
| 1343 | The option is too careful where the rows say nothing at several types | open |
| 1344 | The option cannot read a struct's constructor whose bound names another variable, nor `_all_callbacks` | open |
| 1345 | `[u0]` holds items of `u0`'s own type, so `push!([u0], u)` needs one type. `U[u0]` does not (Numerics `march`) | a line for the porting guide |
| 1346 | 1313 stays: nothing is asked of a family's membership before its first use | open |
| 1347 | Gate n155's child process ends without a word, once in some two hundred runs, before the stage too (`../oracle-runs/open/n155-repeated.log`) | open |

The review's findings, 1348 to 1357, are in [REVIEW.md](REVIEW.md); 1348 to 1352 are repaired. Found at the repairs (v1.13.2 has no package check, so has none of them):

| ID | What | State |
|---|---|---|
| 1358 | A *wider* method defined in a session after the module's end, beside an earlier narrower one of another result, is taken: `Base.length(x::M)::String` in the module, then `Base.length(x::X)::Int = 1`. `f(x::X)::Int = length(x)` raises at `M()`. In the module itself the pair is refused | open |
| 1359 | A struct with a parameter under another one, `struct N2{T, S<:Union{Nothing,T}}`, is refused at its constructor ("a new of … no known struct"), as `S<:T` is on every head, and so was this one on ec2d7dd. a4800b6 took the struct alone, and overflowed at every method that reads one. `b::Union{Nothing,T}` in a struct of one parameter passes | open |
| 1360 | Whether two traits share a type was asked of the member types known, and not of a family declared as a member. So a tie at `Vec{T}` in both passed at the module's end. Rule 10 asks the same question of a method's parts; I have no program for that | repaired, n457 |
| 1361 | `f(x::T, z::U)::U where {U, T<:Union{Nothing,U}}` is refused, rightly: `f(2.0, 1)` leaves `U` undefined. The message speaks of a conversion, and not of `U` | open |
| 1362 | The pairs with Julia's methods ask a second method of who writes `Base.:(==)(x::M, y)` (for `missing` and a `WeakRef`) or `Base.convert(::Type{M}, x)` (for an `M`). Each raises in plain Julia. My choice: refused | a choice |
| 1363 | `g(x::X)` beside `g(y::Y)`, with no type in both, passes, and the later membership that makes a tie is told by a warning. To refuse it at once would cost TextTables' `table` and every pair of lists of two traits. My choice: passes, as for rule 17 between two packages | a choice |

Of 1337 (gate n86) one thing more: since merge6 it failed in the runs that took 53 to 56 s and passed in those of 95 to 137 s. Both the review's runs failed, one of them on a4800b6. So its reading depends on the run, and not on the repairs.

# The rule, for the reviewer

**The rule in five lines** (for traits §14.1):
1. A method is checked at values that stand for all its callers' values: at each open place a type of its own that is known only by the bound.
2. A variable `T <: X`, a family `Vector{<:X}` and a value written `x::X` are each such a type. One variable is one type; two places written `X` are two. (Not yet so: a function at `Callable`, and an intersection.)
3. A bound that is a union of closed types is no open place: the method is checked once for each part.
4. A box is read only where the signature or the code names it. A box of `X` is made only of a value known to be in `X`.
5. A call is right if it is right at every type under the bound: what the trait states answers, a method narrower than the bound owes every wider signature's result, and no two methods tie. The last two are asked of the methods, once, where the module ends, and not at each call.

**Two limits that the rule does not hide:**
- **Functions are at their box still** (1338, 1356). `same(g, h)` with `same(::T, ::T)` at two functions passes, and raises. So do two functions in one `Vec`, and a method for the box given the function itself.
- **The option `unions = true` reads two types** (1357). A call that compares three values of a list needs three: `g(t::Union{Tuple{T,T,Any},Tuple{T,Any,T},Tuple{Any,T,T}})` at `(v[1], v[2], v[3])` "takes a union", and raises at a union of three types. No natural program is known.

**What would show it wrong:**
- A program that passes, has no `@assume` and no function among its values (1338), and raises a `MethodError`, `TypeError` or an ambiguity at values of its declared types. `formal.sh compare` with a new seed looks for one. The seven left at seed 8 are a method that never returns, and a test `x isa S` with `S` not in the trait now, which is asked again when `S` joins.
- A right program of a port that it refuses, and whose author cannot say which member it would fail for.
- For rule 3: a package with a bound of many parts, or several such variables. The readings multiply (two variables, four types each: 16), and past 256 the method is refused with these words. No module here comes near: see the times.

**The alternative that keeps more:** read `x::X` at the box, and ask at each call whether the callee would tell a box from a member: whether it names the box, or one variable at two places.
- It keeps `g(x, x)` at an intersection, and the dead branches above.
- It keeps one code for both, as the compiled code for an unknown member is the box's.
- But the question has to be put at every place where a type is compared: calls, `===` of types, constructors, tests, conversions, results. 1311, 1312 and 1314 are three such places that were missed. A stand-in needs no such list: no method, type or box is written for it, so nothing fits it by accident.
