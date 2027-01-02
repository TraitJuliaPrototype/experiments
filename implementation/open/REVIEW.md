# Review of the stage `open` (E-1034): what the package check reads an open value at

- The reviewer did not build the stage. Stage: TraitWorld a4800b6 (`open`); base: ec2d7dd (`merged`); Julia c871c0bf98. Date: 2027-01-02.
- The reviewer's programs, scripts and logs are in `review/`. The numbers below name their log there, or the builder's log in `logs/`.
- "Wrong pass": the check passes with no `@assume`, and the run raises a `MethodError`, a `TypeError` or an ambiguity at values of the declared types.
- "Right, refused": the check refuses, and the author's calls run.

## Verdict: merge after named repairs

**The rule is right.** None of 387 programs refutes the reading of an open value at a stand-in, or of a union part by part. The code falls short of the rule's lines 4 and 5 in places. Nine of my wrong passes are new with the stage: 6 of kind A, 2 of kind B, 1 of a function at its box. (A tenth passes at the union itself, which the stage does not read on purpose.)

Before the merge:
1. **Ties among the module's own methods of another's function** (`Base.:+`). The own-function branch asks for them, the new branch `by_own_method` does not. New with the stage.
2. **A narrower own method of another's function with another result.** `_trait_entries` leaves out the methods of the same package. Partly new.
3. **A call at a closed type made of an open value,** `op(Vec{X}(x, x))`. New at `x::X`.
4. **The stack overflow** at `T <: Union{Nothing,U}`. Right programs that the base took.
5. **A package's own conversion to a box.** Right programs that the base took.

Repairs 1, 2, 3 and 5 are tried (`review/repairs.diff`, 17 changed lines with repair 4). With them: no entry of the twelve modules is lost, the 547 programs answer as before, the gates stand as they stood, and the 8 new wrong passes of kinds A and B are gone (table below). Repair 4 has two forms, one of which lets 3 others through; it needs a choice of the builder's.

Not before the merge, but recorded: functions at their box (question 2), the order of Base's rows and the module's own method (question 3), the option at three types (question 5).

## 1. Is the rule right?

**Programs.** 12 files, 387 programs, each loaded as a fully typed package and then run (`review/p1.txt` to `p12.txt`, `cases.jl`). Wrong passes:

| File | Programs | Base | Stage | With the repairs |
|---|---|---|---|---|
| p1: two values, places, loops, guards, two traits | 48 | 16 | 0 | 0 |
| p2: containers, union bounds, boxes | 52 | 11 | 1 | 2 |
| p3: ties, narrower results, parameters, default bodies | 32 | 0 | 1 | 0 |
| p4: results in loops, own methods of Base's functions | 40 | 9 | 7 | 4 |
| p5: families, parts of a union, boxes | 37 | 5 | 1 | 1 |
| p6: the smallest forms of p4's | 31 | 9 | 8 | 6 |
| p7: an operation's results kept over rounds of a loop | 22 | 0 | 0 | 0 |
| p8: closed unions | 15 | 7 | 7 | 7 |
| p9: own methods of Base's functions; a part that is another variable | 23 | 6 | 9 | 4 |
| p10: ordinary style | 49 | 1 | 0 | 0 |
| p11: functions | 20 | 5 | 6 | 0, with question 2's trial |
| p12: a struct of the trait made from `x::X` | 18 | 2 | 4 | 0 |

(`review/logs/p*-{merged,open,fix}.log`, last line of each.)

- **What the stage gains is large.** In p1 and p2 27 wrong passes of the base become 1. The one left is an assertion, `y::typeof(x)`, which traits §14.1 lets through on purpose.
- **Where I expected the rule to break, it held:** three values of three types in varargs, two values of one call kept over the rounds of a loop, closures, `ntuple`, comprehensions, recursion, lists of a struct's family, values read twice from a place.

**The 44 wrong passes of the stage, by what stands behind them:**

| Count | Kind | The rule or the code? |
|---|---|---|
| 18 | the module's own methods of another's function (A) | the code: line 5 is not asked there |
| 13 | closed unions, `a = [mk(i)]; push!(a, mk(j))` | neither: no open value, and the same on the base |
| 6 | functions at their box (finding 1338) | the code: line 2 is not done there |
| 4 | a struct that is no member, made from `x::X` (B) | the code |
| 1 | `y::typeof(x)` | neither: on purpose |
| 1 | the union itself as a type | neither: the count's question |
| 1 | a later plain package gives a member its own `Base.length` | neither: a plain package is not held to anything |

**The model against the check,** seeds the builder did not use, 2,880 programs each (`review/logs/formal-open/seed11.log`, `seed12.log`):
- The model refuses and the check takes 9 and 1 methods. 9 of these 10 are of known kinds: recursion without end, a test at a type that is no member yet, a place where the model is imprecise.
- One is new: seed 11, program 950. It is kind B.
- The model takes and the check refuses 396 and 408 methods.

### The programs that refute the code (smallest forms, `review/key.txt`, `logs/key-open.log`)

`X` is a trait with one operation `op(x::X)::M`; its members are `M`, `S`, `N`.

**A1. A tie.** Base: refused. Stage: passes.
```julia
Base.:+(x::M, y::X)::M = M()
Base.:+(x::X, y::M)::M = M()
f(x::M, y::X)::M = x + y          # f(M(), M()): + is ambiguous
```
The same with an own function `plus` is refused, with a good message.

**A2. A member's own result.** Base: passes. Stage: passes.
```julia
Base.length(x::X)::Int = 1
Base.length(x::M) = "a"
f(x::X)::Int = length(x)          # f(M()): MethodError, convert(Int, ::String)
```
**A3. The same at two places.** Base: refused. Stage: passes.
```julia
Base.:+(x::X, y::X)::M = M()
Base.:+(x::S, y::S)::Int = 1
f(x::X, y::X)::M = x + y          # f(S(), S()): MethodError, convert(M, ::Int)
```
The comment at `by_own_method` says that a member's own method "of another package is held to what it says". That is so. One of the same package is not.

**B. A struct that is no member.** Base: refused. Stage: passes.
```julia
struct Vec{T}; a::T; b::T; end    # (no member of X)
f(x::X)::M = op(Vec{X}(x, x))     # f(M()): no method op(::Vec{X})
```
- The check says that `f` returns `Union{}`, and no fault. At `x::M` the same line is refused.
- The cause: the call counts as open only by what is known of the value's fields. Its types are closed, and the open branch never asks whether a method is there.
- The base has the same hole at `x::T where {T<:X}`. The stage reads `x::X` so too, and brings the hole with it.

## 2. Functions stay at their box (1338)

**The limit can stand for now, if the references and the message say so.** It breaks the rule for a reader in four shapes only, all with two functions at one variable or a function's type made into another type (`p11.txt`, 6 wrong passes of 20):
- `same(g, h)` and `Vec(g, h)` at two arguments;
- the same at `F <: F1, G <: F1`. This is the worst: the author wrote two variables;
- `Hook(g).f = h` (new with the stage: the base refused the conversion, for want of a statement), and `convert(typeof(g), h)`;
- a method for the box, `g2(::Dynamic{F1})`, given the function itself.

Functions in fields and in vectors are read right already.

**I tried it: two lines of `standin.jl`** (the two places where `_is_callable(Xc)` keeps the box).
- p11: 6 wrong passes become 0 (`logs/fn/p11-fix.log`).
- The 547 programs: none lost. p10: one more right program refused, `for k in (g, h); n = k(n); end`.
- The twelve modules: **7 entries lost** (the run held the repairs too, and they alone lose none):
  - TextTables `sort!`: `sortperm(…; by = f)`;
  - ODECore `jacobian!`: the narrowing in `_own_jacobian!`;
  - ODECore `rhs_function`: `unwrap` at a stand-in;
  - ODECore `ODEProblem`, four methods: `default_dynamic` at a stand-in.

**What stands in the way:** rows for two functions of the library (`unwrap`, `default_dynamic`), a row for `by =`, and a callee that is one of two. That is a small stage, not a limit of the design. I would do it next, and not hold this merge for it.

## 3. What the new rule refuses that is right

**The twelve modules and the 547 programs lose nothing that is right.** 599 of 605 entries pass before and after. One program of 547 is lost, and it raises (`minmax` at a trait with no order; `logs/lost.log`).

**In ordinary style** (p10, 49 programs): the stage refuses 11 right programs, the base 8, the stage with the repairs 9.

Right programs that the base took and the stage refuses:

| Program | The message | Would an author understand it? |
|---|---|---|
| `x === nothing ? d[1] : x` at `T <: Union{Nothing,U}` ("a default for nothing", "push unless nothing", a column with `missing`) | not yet: the pass raised `StackOverflowError` | **No.** Repair 4 |
| `f(n::Int)::Dynamic{X} = n` with the package's own `Base.convert(::Type{Dynamic{X}}, n::Int)`; the same by a struct's field | a box of `X` made of a value that is not known to be one: `Int64` | **No:** the author declared the conversion, and traits §8.1 names such. Repair 5 |
| `x == y` with the module's own `Base.:(==)(x::X, y::X)::Bool` | no method for … `convert(Type{Bool}, <:BoolLike)` | **No:** the author wrote `::Bool` |
| `min(x, y)` with the module's own `Base.isless` at the trait | nothing states what `min` returns | Yes: it says what to write. But `sort` passes, so it surprises |
| `typeof(x) === typeof(y) ? same(x, y) : …` | no method for some type under the bound | Partly: the test settles it, and the message does not say that tests of two types are not read |
| `z = i == 1 ? x : y; g = () -> op(z); g()` | a callee that holds a stand-in has no known owner (… not yet read so) | **No.** The closure has one type for each of the two values; `op(z)` itself passes |
| a call that ties only at a type that is no member now | an ambiguity for some type under the bound | Yes, and it is the rule: a later member could be that type |

- The `==` case comes from the order in the code: Base's row (`BoolLike`) is taken before the module's own method is asked. One line in the declared branch did not repair it; I left it there.
- Refused before and after, with clear words: `[x, y]` ("`X[x, y]` names the type they are kept at"), 9 variables of two parts each (past 256 readings), `something(x, y)`, `x in v`.
- **Gained:** `x + y` with the trait's own `+`, a pipeline with the module's own `∘`, and a tie that a third method settles.

## 4. The alternative: read at the box, ask at each call

**The stand-in keeps more, and the builder's reason is right.** A box differs from a member at many places that are no calls of a method: the base failed at a dozen in p1 and p2, among them `isdefined`, `nameof`, `issingletontype`, `convert`, `ntuple`, varargs, tuples, constructors and keywords. Each would need its own question, and a place nobody thought of passes silently. With the stand-in such a place is refused.

What the alternative would keep is small:
- `same(x, x)` at a value of an intersection `All{X,Y}`;
- branches that a test of `typeof` settles;
- calls in branches that no value reaches.

The losses at `==`, `min` and conversions do not come from the stand-in. They come from the order of the rows, and can be repaired under this rule.

**What would show the rule wrong:** a right idiom, common in packages, that holds only because two values are of one type and whose author cannot write `T` for it. I found none.

## 5. The option `unions = true`, and the count

**Is `Union{T, T_2}` enough for every union? Almost, but not in general.**
```julia
function g(t::Union{Tuple{T,T,Any}, Tuple{T,Any,T}, Tuple{Any,T,T}})::M where {T}; M(); end
function f(v::Vector{T})::M where {T}; g((v[1], v[2], v[3])); end
```
- The option says "takes a union". It runs at `Union{Int,String}`. At `Union{Int,String,Float64}` it raises: no method `g(::Tuple{Int,String,Float64})` (`logs/uni-open.log`, program 4).
- The reason: of three values of two types two are always alike. In general a call that compares `k` values needs `k` types.
- The same as four methods of `g(a, b, c)` is refused, but for a tie between them and not for this.
- I know no natural code of this kind. It is a limit to write down, or to close: refuse where the call is covered only by splitting a union over a variable that stands at two places.
- Types with different methods are no trouble: each call at `T` and `T_2` is answered by the bound alone. 42 programs: 21 take a union and run, 1 takes one and raises (the one above), 10 need one type (9 rightly), 10 are refused as shipped. (`sizeof(T)` counts as running: it raises an `ErrorException`, which the check does not promise to find.)

**20 of the 184, drawn at random** (`review/draw.py`, seed 20270102; `review/drawn.jl`, `logs/drawn.log`): each called at real unions of two and of three types, with values of each of the types. **All 20 run, at two types and at three.** They are 15 of ODECore, 2 of SortedMaps, and 1 each of PlotCore, TableCore and TraitArrayTools. Most read a field, make a record or hand a function on.

**The counts are right.** I counted again from `logs/unions.tsv.gz`: 184 and 93, 70 of 98, 23 of 179 (`logs/draw.log`).

**Is the table's conclusion fair? In words yes, in its percentages not quite:**
- **34 % is a fact about these twelve modules.** 67 of the 93 stand in two packages over numbers that were written for this project, Uncertain (46) and Numerics (21). Uncertain is largely one pattern, a method for `Measurement{T}`, many times. Without Uncertain the share is 21 %, without both 14 %. The 547 programs give 15 %.
- **"13 % with no number bound" hides numbers.** 19 of these 23 are over numbers: 16 are ODECore's, whose `T` is a state number with the bound written at the struct and not at the method; 2 are TraitArrayTools' `Interpolable`, which has `+` and `*`; Numerics' `march` holds the state of a solver. The other four are `parsecell!`, twice, which asks for `T` itself, and two that the check does not read (`_all_callbacks`, `ParamIntegrator`'s constructor).
- So the honest sentence is stronger than the table: **what needs one type computes with values of `T`, or asks for `T` itself (`zero(T)`, `tryparse(T, s)`). Nearly everything else takes a union.**
- **"Needs one type" is by what the bound states, not by what raises.** `Float32 + Float64` runs. `+(a, b::Self)` does not say so. Of the 70 programs said to need one type and run at a union, 44 give a value; 30 of them only because nothing is stated of a generator or a `Dict(…)` of several types.
- A decision should also know that the option asks only for unions of types that are each one type. A call may bind `T` to `Any` or `Real` as well (`f(Any[1, "a"])`). It is the same question, and the same answer would serve.

## 6. The code: what it does that the five lines do not say

| Special case | A rule behind it? |
|---|---|
| `by_own_method`, `OF_ITS_CODE`: the module's own method of another's function answers at an open value | The rule (line 5), but half of it: no tie is asked, no narrower method. It exempts Julia's own root, and a call that is given a function |
| `_trait_entries` leaves out methods of the same package | A case: the comment gives no reason. The own-function branch covers only own functions |
| A call counts as open by what is known of its fields, with closed types | A case. It gives B |
| The box fault (line 4) skips a value kept in a box or a wrapper, and every trait of functions | A rule for the first. The second is 1338's limit |
| The box fault ignores the package's own conversions | A case, against traits §8.1 |
| Functions and intersections stay at the box | Said in line 2, as "not yet" |
| `is_closure_type`: a closure is a function's type whose name begins with `#`, where one of two closures is made | A case, and wider than its name: the type of a named function begins so too. I know no program that it harms |
| `keywords_fit!` now ends a declared keyword call that no method takes | The rule (line 5) |
| `in_parts!`, `_part!`: one reading for each part | The rule (line 3). A part that is itself a variable is not thought of: the overflow |
| `MOST_PARTS = 256`, and the cap of 60 methods in `own_tie` | Limits. The first is refused with clear words. The second is silent: a tie among more than 60 methods is not reported |
| `by_items` (1340): `sort` and `maximum` ask their items | The rule (line 5), for the functions listed |
| The option's twins in `_gen`, `substitute`, `narrowed_spec` and a global `TWINS`, run also when the option is off | Neither. The builder's times show no cost (`logs/times.log`: 68.6 s and 68.1 s over the twelve modules). But it puts an open question's machinery into the main path |

**One thing I would change in the shape of it.** Ties and narrower results are asked at the call, by three different pieces of code: own functions, the trait's operations, now others' functions. The module's methods of one function can be asked once, in pairs, at the module's end: no two tie below a trait, and a narrower one keeps the wider's result. Then a caller needs no question, the cap of 60 falls away, and A cannot come back at a fourth branch. With my repairs 5 of the 18 programs of kind A still pass wrongly: ties of `isless` (2) and `show` (1), which Base declares, and of `length` and `getindex` (1 each), which have more than 60 methods.

## The trial repairs

`review/repairs.diff`, 17 changed lines in `bounds.jl`, `declared.jl` and `standin.jl`. They show the cost, and are not meant to be merged as they stand.

1. After `by_own_method` answers, ask `own_tie`, as the own-function branch does.
2. `_trait_entries(…; own = true)` from `in_parts!`: the same package's methods too.
3. In the open branch: a call whose types hold no stand-in asks `settles!`.
4. A part that is another variable. Two forms:
   - *that variable's own stand-in* (in the diff): every right program passes again; three programs pass wrongly at a vector of the trait, `f([M()], X[S()])`, which the base refused;
   - *a new stand-in under that variable* (`logs/fix-below/`): those three are refused; but `x === nothing ? z : x` with result `U`, and the column with `missing`, are refused too.
   - I would take the second with a narrowing after the test, as `T <: U` has; it is the one that keeps line 1.
5. The box fault is left out where a conversion of the package's own takes the value.

| Check | Stage | With the repairs |
|---|---|---|
| Twelve modules, entries that pass | 599 of 605 | 600 of 606: none lost, one more is read |
| The 547 programs, and the 321 at a trait | 435, 256 | 435, 256 |
| The 231 gates that ask the library alone (`logs/gates-open.txt`, `gates-fix.txt`) | 228 | 228, the same three fail |

The three that fail: n130 is known, n75 finds no environment in my runner, and n86 is finding 1337 (`similar`, "wider"). n86 failed in both of my runs, one on each arm. So it is not as rare as one in thirteen; I did not look further. The modules and programs: `logs/modules.log`.

## What I did not get to

- The library's own suites, Base's tables and the trimmed builds on the repairs. They ran on the gates only.
- The 37 methods of the modules that the count leaves out, 22 refused alone and read at their callers and 15 with no variable that a call gives a union: I did not ask whether a call can give them one all the same.
- The builder's times: read, not measured again.
- The builder's repairs beyond the rule (1340 and the lists of n86 and n170) are read in the diff only.

## Findings, ready for the list

For each: programs and logs in `experiments/implementation/open/review/`, this file (E-1034).

| ID | Finding | State |
|---|---|---|
| 1348 | **Ties among the module's own methods of another's function pass.** `Base.:+(x::M, y::X)::M`, `Base.:+(x::X, y::M)::M`, `f(x::M, y::X)::M = x + y`: passes, and `f(M(), M())` is ambiguous. ec2d7dd refused it. Also `length` at two traits, `getindex`, `clamp`, a keyword `sum`, and `isless` and `show`, which Base declares (these on ec2d7dd too). | before the merge: `own_tie` after `by_own_method`. Proposal for the rest: ask the module's methods of one function in pairs at the module's end |
| 1349 | **A member's own method of another's function may give another result in the same module.** `Base.length(x::X)::Int = 1`, `Base.length(x::M) = "a"`, `f(x::X)::Int = length(x)`: passes, and `f(M())` raises in `convert`. 892's rule holds for other packages' methods alone. On ec2d7dd too for one value; new for `+` at two and for `getindex(x::X, i::T)`. | before the merge: `_trait_entries` with the package's own |
| 1350 | **A call at a closed type made of an open value is not asked.** `f(x::X)::M = op(Vec{X}(x, x))`, `Vec` no member: passes with the result `Union{}`, and raises at every value. ec2d7dd had it at `x::T where {T<:X}` alone. Found by the model, seed 11, program 950. | before the merge: `settles!` in the open branch |
| 1351 | A part of a union that is another variable, `f(x::T, d::Vector{U})::U where {U, T<:Union{Nothing,U}} = x === nothing ? d[1] : x`: "not yet: the pass raised StackOverflowError". ec2d7dd took it. | before the merge: two repairs tried, one too wide at a vector of a trait, one too narrow after `=== nothing` |
| 1352 | A package's own conversion to a box, `Base.convert(::Type{Dynamic{X}}, n::Int)::Dynamic{X}`, does not count: `f(n::Int)::Dynamic{X} = n` is refused ("a box of X made of a value that is not known to be one"). ec2d7dd took it; traits §8.1 names such conversions. | before the merge: one condition in the box fault |
| 1353 | Base's row is taken before the module's own method: with `Base.:(==)(x::X, y::X)::Bool`, `x == y` is read as `BoolLike` and refused; with `Base.isless` at the trait, `min(x, y)` is unstated. ec2d7dd took both. | open; a right program refused |
| 1354 | Two right programs lost where two values of a trait meet: `typeof(x) === typeof(y) ? same(x, y) : …` (a test of two types narrows nothing), and a closure over one of two, `z = i == 1 ? x : y; g = () -> op(z); g()` ("a callee that holds a stand-in has no known owner"). ec2d7dd took both. | open; write `f(x::T, y::T)`; the callee with 1356 |
| 1355 | **No open value at hand:** `mk(i::Int)::Union{Int,String}`, `a = [mk(i)]; push!(a, mk(j))` (or `a[1] = mk(j)`) passes and raises in `convert`. On ec2d7dd too. 13 of the review's 44 wrong passes. | open; the container made from one value of a union is read at the union |
| 1356 | On 1338: functions read at a stand-in take two changed lines. The 6 wrong passes of the review's 20 programs over functions are gone. Cost: 7 entries of the twelve modules (TextTables `sort!`; ODECore `jacobian!`, `rhs_function`, four of `ODEProblem`). Wanted for it: rows for `unwrap`, `default_dynamic` and `by =`, and a callee that is one of two. One of the 6 is new with the stage: `r = Hook(g); r.f = h`. | open; a small stage of its own |
| 1357 | The option `unions = true` reads two types, and a call that compares three values needs three: `g(t::Union{Tuple{T,T,Any},Tuple{T,Any,T},Tuple{Any,T,T}})` at `(v[1], v[2], v[3])` "takes a union" and raises at `Union{Int,String,Float64}`. No natural program is known. 20 of the 184, drawn at random, run at unions of two and three types. | open; the option's limit, to be written down |

# Addendum, 2027-01-02: what was done with each finding

By the builder, after the review. Heads: TraitWorld e790344 on `open` (the review read a4800b6). The rules as they are now, the numbers and the logs: [README.md](README.md), "The repairs after the review".

| Finding | What was done | Where |
|---|---|---|
| 1348 | **Repaired, by the proposal and not by the trial.** The methods of one function are asked in pairs, once, at the module's end: the module's own among themselves, and each with Julia's. `own_tie` at the calls is gone, and its cap with it. All 18 programs of kind A are refused, the five that the trial left among them | `tie_faults` (`bounds.jl`), gate n457 |
| 1349 | **Repaired.** A narrower method of another's function gives the result of the package's own wider one too | `_trait_entries` (`declared.jl`), gate n452 |
| 1350 | **Repaired, by the shorter form:** such a call does not count as open | `call_rule` (`bounds.jl`), gate n459 |
| 1351 | **Repaired, by the second form:** a part that is another variable is a type of its own under it, narrowed after `=== nothing` as `T <: U` is. `key.txt` C and two of `p9.txt` pass again. Two more of `p9.txt` stay refused that the review counts as right (a default for `nothing` given as `z::U`, a column with `missing`): they leave `U` undefined at two types (README, 1361) | `_check_signature` (`standin.jl`), gate n458 |
| 1352 | **Repaired** | `by_a_package` (`bounds.jl`), gate n454 |
| 1353, 1354, 1355 | Left open, as the brief of the repairs says | the findings list |
| 1338 and 1356 | Left open. The README's rule says now that functions are at their box still, and what that lets through | README, "The rule, for the reviewer" |
| 1357 | Left open. The README names the option's limit of two types | the same |
| §6, the option in the main path | **Moved.** The twins stand in `bounds_unions.jl`, behind one switch that the option alone sets | `TWO` |
| §6, the cap of 60 in `own_tie` | Gone, with it | |
| §5, the table's percentages | The numbers stand. The review's own sentence says it better, and is taken over below the table | README, "What it found" |
| n86 in the review's runs | 1337. It depends on the run: README, under the findings | |
| "What I did not get to": the oracles on the repairs | Run on e790344 | `../oracle-runs/openfix/README.md` |

Found at the repairs: 1358 to 1363, in the README. One of them, 1360, is a fault of the stage's base that the pairs made visible (a family that two traits share was not counted), and is repaired.
