# chk4: ordinary code passes the check (E-974)

**Builds.** Needs both together: julia branch `chk4` (308e704cce, built in `wt/chk4-julia`: `next` 38e69505a4 and one commit, a7f6a99b7a, for finding 740) and TraitWorld branch `chk4` (`wt/chk4-tw`). "Before" is TraitWorld 76fc0f6 (`wt/chk3-tw`) on julia 62d9fc68ef (`wt/ops-julia2`). The packages of the path, read only: TraitTables 698cdcd, TraitCSV 46fa247, TraitMakie 7c6fdce, TraitDifferentialEquations 6dd0ccd. The engine is on, unless said. `comp` ran again at the merged heads (TraitWorld 22cef41, julia 308e704cce; `logs/comp`), with the same verdicts, pairs, orders and builds. The other numbers were measured at TraitWorld cee8812; the head, 22cef41, adds only the merge of `unified` a36cf95 (stage quick, which does not touch the check), at which the oracles ran.

**The question.** The aim is one session from a CSV file to a binary (`writeup/plans/2026-12-24-one-session.md`). No package on that path is in a fully typed mode, so the check's guarantee does not reach it. This stage brings the check to where they can be: it repairs what ordinary code meets, by rule, and counts what is left on the path's four trait modules and whose it is.

# What decides, written before the first change

*Nothing in this section is changed after the first run on a changed library.*

- **No wrong acceptance added** on any earlier file: the corpus, the twins of `chk1` to `chk3`, the probes, the random programs, the pairs.
- **The named programs pass, run and build:**
  - 740: a right-hand side that ends in `@. du = -p * u`, given to `ODEProblem`, in a session and in a binary; boxed, kept by `compiled_for`, and stored as itself in a `Vector{Callable{A, Nothing}}`. The caller sees `nothing`. At any other declared result nothing changes: a wrong result raises, or is refused, as before.
  - 730: a checked package makes a value of another checked package's struct whose constructor is Julia's implicit one, plain and parametric. An argument that does not convert to its field's type is refused at the caller. A constructor its owner wrote is read by its owner, as before.
  - 717 and the rest: `findfirst(isequal(x), v)` at an open `T`; `h.a === nothing ? … : h.a + h.b` at an immutable struct; `any(isequal(k), v) ? a : b`; `map` with an answer of several types; `accumulate!`; dispatch on two variables. By a rule; what would need a list of functions is left out and said so. Each right program has a wrong twin beside it that stays refused.
- **No verdict depends on the load order:** `mine.jl`, `many1.jl`, `many2.jl`, `pairs1.jl`, `settle.jl` as at chk3, and the new cases with a second package in both orders.
- **ODECore's first check in a session is no slower than before,** and the 8 % that chk3 added is located by a profile.
- **The path's four modules:** no entry that passes before is lost without a reason in one line; each cause left is the port's, the check's, or a missing declaration of Base's.
- **What would show a repair wrong as a rule:** it needs a list of functions; it accepts one of the wrong twins; it drops a result that a caller reads.

# Results

## Rule choices (they change what users see)

- **740, a function called for its effect.** At `Callable{A, Nothing}` the result is dropped, and the caller sees `nothing`. `f!(du, u, p, t) = @. du = -p * u`, which returns `du`, is a right-hand side. This is the rule of the declared effect: Rust's `Fn(A)` with a block that ends in `;`, Swift's `(A) -> Void` with a discardable result. It holds
  - in the box's call, at a value `compiled_for` keeps, at a function stored as itself in a `Vector{Callable{A, Nothing}}` or a field, wherever the call's matched signature states `Nothing`;
  - in the check: code read at `A` against `Nothing` may return anything;
  - at `Nothing` alone. At `Union{Nothing, Int}`, `Any` and every other type a wrong result raises, or is refused, as before. Where several signatures may take a call, only where each of them states `Nothing`.
- **754, an operation at the type states its result in the member's type.** `Base.tryparse(::Type{Self}, s::String)::Union{Nothing, Self}` gives `Union{Nothing, T}` at `T <: CSVCell`: Rust's `T::from_str`, and what `one(::Type{Self})::Self` does already. Every member is held to it. So a trait with such an operation has its variable read as a member, not as the box: the box has no such operation.
- **`compiled_for(c)`, at a `c` known by its trait, is read at a wrapped object of one unknown type.** Two such wrappers are not of one type.

## The rules

1. **Dropped at `Nothing`** (740; julia and the library): above.
2. **Julia's implicit constructors are Julia's code over the field types** (730). They convert each argument to its field's type and make the struct, so a caller in another package rests on those conversions, and is refused where one has no method. Told by the constructor's body, not by a name. A constructor someone wrote is its owner's, as before.
3. **Two reads of a field that no code can write give one value.** `h.a === nothing ? … : h.a + h.b` tells the second read of what the first found, at an immutable struct's field (or a `const` one), read by Base's own `getproperty`, of a variable not assigned between.
4. **What a function's answer says of its argument, Julia's own inference tells** (`isnothing(x)`, `!isnothing(h.a)`): at concrete types, from the one method the call runs.
5. **A method that names one variable at two places takes the calls where the two types are one.** `same(x::Tag{T}, y::Tag{T})` beside `same(x::Tag{T}, y::Tag{S})` is an arm with the two taken for one, and only that. A type `Any` stands for no one type.
6. **What code given to Julia's code answers stays an answer after a test of it.** `get!(() -> k isa Int ? "a" : 1, d, k)` is refused at the `convert(Int, "a")` that Julia's code makes of it. (Rule 4 made this visible: without it, that raise would have passed as Julia's own.)
7. **A call that the build's replacements of Base make is asked of them.** The engine reads Julia's code with those replacements (as the build has them), and asked its lookups of the session's methods alone. Since logging prints in a program (stage err), `@info`'s logger is a `Symbol` there, and only a replacement takes it: `@info` was refused. Where no method of the session takes a call of Julia's, a replacement that covers it gives its result.

## The criteria

| Criterion | Result |
|---|---|
| No wrong acceptance added | **Not met in one row of 1,950:** `R:twovars-dict`, which names what it rests on (below). Three wrong acceptances of the earlier files are gone. The random programs: the same 5. The first versions of rules 2 and 4 added three more (`get!` with an answer of two types, and M36 lost); the earlier twins and the corpus showed them, and rule 6 is the repair |
| 740: `f!` in a session and a binary | **Met** (`rhs.jl`, `effect.jl`, gate n268) |
| 730 | **Met** (`I:*`, CF5 to CF7) |
| 717 and the rest | **Met but for `map` with an answer of several types** (left out: 779) and, where no declaration of Base's states the result, `map`, `accumulate`, `cumsum`. `findfirst(isequal(x), v)`, the field's test, `any(isequal(k), v) ? a : b`, `accumulate!` at right code and dispatch on two variables pass |
| No verdict depends on the load order | **None added; 7 of the earlier files' cases still differ by order** (8 before: `any-iterate-elem` is gone). And one body has two verdicts by the process that checks it: `@info` (784) |
| ODECore's first check no slower; where chk3's 8 % are | **Met,** below |
| No entry of the path lost | **Met** |
| A rule that needs a list of functions | None does. `isnothing`, `!`, `map` appear in no rule; `!` of a test's answer is read as Julia reads it |

## The path from the CSV file to the binary

Entries of the four trait modules, as pass / refused / not yet. "Before": TraitWorld 76fc0f6 on julia 62d9fc68ef. Both on the ports at stage `sch`'s heads (TraitTables 698cdcd, TraitCSV 46fa247, TraitMakie 7c6fdce, TraitDifferentialEquations 6dd0ccd). Logs: `logs/path-s-chk3-tw.log`, `logs/path-f-chk4-tw.log`.

| Module | Before | Now | What passes now |
|---|---|---|---|
| TableCore | 27: 15 / 7 / 5 | 26: 17 / 4 / 5 | `rows`, `head`, `sortby` |
| CSVCore | 19: 14 / 2 / 3 | 18: 16 / 0 / 2 | `parsecell!`, twice |
| PlotCore | 108: 87 / 0 / 21 | 108: 87 / 0 / 21 | — |
| ODECore | 171: 95 / 26 / 50 | 169: 97 / 25 / 47 | `add_tstop!`, `interp!`, `auto_dt_reset!`, `getproperty` of the integrator |

- **No entry that passed is lost.** The four entries fewer are the equation methods that `@implement` writes for a trait (`_equation_value`): the library's machinery, no code of the package. Three of them passed before.
- `f!` of ux1 (`rhs.jl`) runs in a session and as a program with the same output (`logs/path-rhs*`).

**What is left: 104 entries (before 114), by the first cause each has** (`owners.py`; what follows from a value typed `Any` is not counted again):

| Whose | Cause | Table | CSV | Plot | ODE | Now | Before |
|---|---|---|---|---|---|---|---|
| **Base's** | `Float64(x)`, `Int(x)`, `convert` to a number | 4 | | 4 | 6 | 14 | 14 |
| | `getindex`, `length`, `iterate`, `getproperty` | | | 3 | 9 | 12 | 15 |
| | arithmetic | | | | 3 | 3 | 3 |
| | `any` of a function at a vector of boxes | | | 1 | | 1 | 1 |
| | `string(x)` | 1 | | | | 1 | 1 |
| | *all* | | | | | **31** | **34** |
| **The check's** | a method's `where {L}` without the bound its struct states (781; with the bound repeated it passes) | | | | 8 | 8 | 8 |
| | a field read off a box through `_field_type_at` (783) | | | | 4 | 4 | 4 |
| | an arm under a concrete struct, or on another variable's family: no stand-in stands under it | | | | 4 | 4 | 2 |
| | `tryparse` at a type (754) | | | | | 0 | 2 |
| | *all* | | | | | **16** | **16** |
| **The design's** | the fields of an open schema by reflection (756) | 2 | | | | 2 | 2 |
| **The port's** | a field typed `Callable` given an untyped function (671) | | | | 27 | 27 | 29 |
| | Cairo's functions: `@assume` or a fully typed shim | | | 13 | | 13 | 13 |
| | an untyped keyword or argument (`Newton(; tol)`, `core_rhs!`) | | | | 6 | 6 | 6 |
| | a function of a package in no fully typed mode | | | | 5 | 5 | 6 |
| | an obligation on another package of the path that does not pass whole | | 2 | | | 2 | 1 |
| | the package's own function at `Any` with several methods | 2 | | | | 2 | 7 |
| | *all* | | | | | **55** | **62** |

**Missing declarations of Base's,** for the design of the typed surface, by what the path and the twins ask for:

| Declaration | Where |
|---|---|
| `Float64(x::FloatLike)::Float64`, `convert(::Type{Float64}, x)`, the same at `Int` | TableCore `floats`, `summarize`, `describe`; PlotCore 367, 636; ODECore 696, 1345 |
| arithmetic at two types: `+ - * / min max sqrt`, `literal_pow`, at a `T` and a `Float64` | follows in TableCore and ODECore 1382 |
| `getindex`, `length`, `iterate` of a container known by a trait, with the element's type | PlotCore 53; ODECore 729, 1049 |
| `string(x)::String` | TableCore `cellstring` |
| `any(f, v)`, `all`, `map(f, v)` with the result of `f` | PlotCore `addlegend!`; twins `map-one`, `map-two` |
| `accumulate`, `cumsum` | twins |
| `shouldlog`, `handle_message` of an `AbstractLogger` | `@info` in a package (784) |
| `+` of a `Union{T, Missing}` | twin `missing-plus` |

## The twins

Each right program beside a wrong one, run at members (`../chk1-review/harness.jl`). Logs `logs/tw-*-f-chk4-tw.tsv`; before: `../chk3/logs/tw-*-f2-chk3-tw.tsv`.

**This stage's** (`ordinary.jl`, 121 cases):

| | Before (84 cases that existed then) | Now |
|---|---|---|
| ok | 42 | 104 |
| false refusal | 39 | 9 |
| wrong acceptance | (3 errors) | 7 |
| passes, no raise | | 1 |

- **Refused though right:** `map-one`, `accumulate`, `cumsum`, `missing-plus` (no declaration of Base's); `map-two`, `map-two-asserted`, `compr-two` (`map` of an answer of several types: the arguments' types go together, and the check reads each combination: finding 779); `N:vector` (778); `field-nested` (`k.h.a` tested, then read: write `h = k.h`, 780).
- **Accepted though wrong:** `I:own-convert`, `I:parametric-stated`, `O:accumulate!`, `O:map!`, `W:result`, `W:result-box`, `W:result-variable`. Each names what it rests on: "rests on Base's undeclared `convert` at …" (the class of rule 14, a conversion the bound does not state). `O:findfirst-index` raises Base's `ArgumentError`, no matter of types.

**The earlier stages'** (1,950 rows): 20 answers change.

| Now ok | Rows |
|---|---|
| false refusals gone | `m:any/mixed`, `accumulate!:right`, `E:dispatch-right`, `E:dispatch-type-right`, `E:dispatch-val-right`, `O:dep-in`, `R:accumulate!` |
| wrong acceptances gone | `copyto1:needs`, `vecofT:needs`, `R:twovars-copyto` |

- `L:copyto` and `L:vector-of` (no answer was asked of them) are refused now: `copyto!(v::Vector{T}, [1, 2])` at an unbounded `T` raises at a `T` that holds no number. At a bound (`T <: Arithmetic`) both pass.
- **One wrong acceptance more: `R:twovars-dict`,** `merge!(d::Dict{T, S}, Dict{S, S}(k => k))`. It names "`merge!` calls `convert(::Type{_S1}, ::_S2)`, which the bound does not state", as `splice!` and `union!` did before. It was refused for another reason: the result of `merge!` was not known.

**Modules that meet** (`load.jl`, each order in a session of its own):

| File | Hole, before → now | Right, refused | Right, passes and runs | Order |
|---|---|---|---|---|
| `../chk2-review/many1.jl` | 2 → 2 | 14 → 8 | 13 → 19 | 2 → 1 |
| `../chk2-review/many2.jl` | 0 → 0 | 14 → 14 | 14 → 14 | 0 → 0 |
| `../chk2-review/pairs1.jl` | 0 → 0 | 2 → 2 | 6 → 6 | 4 → 4 |
| `../chk3/mine.jl` | 0 → 0 | 2 → 2 | 57 → 57 | 2 → 2 |
| `../chk3/settle.jl` | 1 → 1 | 2 → 2 | 19 → 19 | 0 → 0 |

The six more of `many1.jl` are `ring-iterate-right`, `ring-any-right` and `full:unit-right/open`: the consumer calls `Ring{My}(v)`, Julia's implicit constructor (730).

## ODECore's first check in a session

`first.jl`, three pairs in turn (`logs/path-firstf*`), "before" on its julia:

| | Before | Now |
|---|---|---|
| the first check | 19.5, 19.8, 22.6 s | 17.1, 17.7, 17.9 s |
| of it compiling | 12.9 to 15.1 s | 9.8 to 10.2 s |
| the check again in the session | 4.7, 4.9, 5.3 s | 5.0, 5.0, 5.1 s |

The library's load: 200.9 ms at `unified` cb300b1, 198.3 ms now, on one julia (medians of 12, `logs/loadtime-f-err.log`).

**Where the 8 % that chk3 added came from:** `held!`, chk3's own function. Its closures and generators captured types, so each type compiled them again: 96 more instances of `held!`'s closures, `iterate` 30 → 222, `Ref{Any}(::Type)` 112 → 210, about 1.9 s. Found by the list of what a session compiles (`first.jl`, `compiled.py`); the control is the rewrite with loops, after which those instances are gone. A `Set{Any}` of types in `_open_places` cost 2.5 s more in the same way, and that is older than chk3. The rule for the engine: no closure and no hashed set over a type.

## 754's reach

- **Control:** the library without the change (`without754.py`). Over the path's four modules two verdicts change: `parsecell!` at `Vector{T}` and at `Vector{Union{Missing, T}}`, refused → pass. Over the corpus one: CF18, which is this change's row. No pass becomes a refusal.
- **Traits with an operation at the type** (`attype_list.jl`, over the library, Base's sets and the ports): `Additive`, `Arithmetic`, `Bounded`, `Elementary`, `FloatLike`, `IntegerLike`, all read at a stand-in before, for their same-type operations; and `CSVCell`, the one that is new. comp's packages have none.
- **Shapes** (`attype.jl`): `Union{Nothing, Self}`, `Vector{Self}`, `Tuple{Self, Int}` are stated in the member's type. `Type{<:Self}`, and `Type{Self}` beside an `x::Self`, are as they were. A default at the type is refused by `@trait`, as before.
- **At the trait itself, its box or a union of members** the call raises `MethodError`. Where a plain method takes that very call, its result is typed `Any`, not as a member.
- **Members:** a wrong result is refused at `@implement`; at a later method, by its owner or by another package; at a family's member at its first use. A plain package's code keeps its own inference of the method. A closed build prints what the session does.

## 740's reach

| At `Callable{A, Nothing}` | Now | Before |
|---|---|---|
| a box; an element of a `Vector` or a field; passed on; `compiled_for` | `nothing` | raises |
| its value used, `r = h(v); r === nothing ? 1 : 2`, in a method that states `h::Callable{A, Nothing}` | 1 | raises |
| the same in a method with no type for `h`, which is compiled for the function itself | 2: the function's own result | the same |
| a splat, a union of two `Callable`s split | what the function returns, typed `Any` | the same |
| in a tuple, `(h(x), 1)` | raises | raises |
| the function raises | its own error | the same |

At `Union{Nothing, Int}` a `String` raises, also after a test. The same in a plain and in a trait module, with and without the engine, in a session and in a closed build (`effect_build.jl`).

## The earlier tests

| Test | Now | Against |
|---|---|---|
| corpus, engine on | 469 of 484 rows, 13 expected failures, `P1` and `YK` fail; 0 tripwire hits | the same rows fail before |
| probes (11 files) | the same verdict in every file | chk3 |
| random programs (76,375 entries) | the same 5 wrong acceptances | chk3 |
| ports, `ops680` | the same; TraitStatistics 50 entries, not 51 (an equation method) | chk3 |
| `later.sh` | no kept verdict ended | chk3 |
| comp, whole (`logs/comp`) | same tests, texts, pairs, orders, builds (`pnb6` and `prog` do not build, as before) and first results. Two verdict texts differ: Lab's `report` loses a "not yet" (`sort(…; by = kv -> kv.second)`) and is refused for SortedMaps and TextTables alone; `Uncertain` rests on 15 assumptions, not 16 (`any(x -> …, xs)::Bool` is settled) | `../err/logs/comp` |
| `../ops/e2e` (`logs/e2e`) | the same: entries that pass, texts, pairs, kept verdicts, builds (8 small programs and `closed` with 0 errors; `pnb6` and `prog` do not build, as before) | `../chk3/logs/e2e` |
| the standing test (`table.sh`) | PASS, 419 of 432 cases, as before | |
| mutants (15) | all caught (`logs/mutants-f.log`). `ctor-unasked` is printed "NOT CAUGHT": it accepts CF7's package, whose program is right at the one value the row runs | |
| oracles (`../oracle-runs/chk4`), julia 308e704cce, TraitWorld 22cef41 | no unexpected failure: 263 of 265 gates (n75, n130 known), corpus engine off 365 of 484 with 119 known, lib 28 of 29 (`declsigs`, known), suites, the four trimmed builds with 0 errors, scan, sagc 0 findings | |
| Base's six test files against vanilla v1.13.2 | the same counts as before the stage: the differences of open issue 304 (153 of 162 at `ambiguous`, 4 ambiguities) and no other | vanilla |
| the record against the code | two lines were new, and were added to `known.txt` after the run, under open issue 308: CF20's `eltype(c)`, a declared function's call that the session dispatches, as `samekey` there. By reading; no control on the base | |

# What a user sees

- A right-hand side may end in its last assignment; no `nothing` at the end.
- `@info "…" x` in a checked module of a session passes. In a package that is precompiled, and in a build, it is still refused (784).
- `Base.tryparse(T, cell)` at `T <: CSVCell` passes. A member that returns something else is told at `@implement`: ``tryparse's method at A1 infers its result as Int64, outside the declared Union{Nothing, A1}``.
- A value of another package's struct can be made; an argument that does not convert: ``a type's implicit constructor, whose conversion of an argument to its field's type is not known to hold``.
- Still to write by hand: `h = k.h` before a test of `h.a`; a function kept in a typed variable, not in a `Vector{Callable}` literal.

# Findings

| ID | What |
|---|---|
| **717, 730, 740, 753, 754, 755** | repaired. 753: the check asked for the first stand-in of a test that holds none; Julia's own test then. 755: `propose_declaration` proposes `Table{Any}`, a concrete type |
| **728** | open, not small |
| **775** | a build's `main` in a module of `Main` is refused, and `@trait_module` in `Main` itself breaks a build (`OwnershipError`, `RedirectStdStream`) |
| **776** | what the check asked beyond the lookup, `convert` of a typed place at a type not wholly known, passed unsaid: named now ("rests on Base's undeclared `convert`") |
| **777** | two values typed `Any` were taken for one type by a method that names a variable twice: a wrong acceptance of the base, refused now (CF24) |
| **778** | open: a function kept in a `Vector{Callable{…}}` literal is "not yet" |
| **779** | open: arguments whose types go together (`map` of an answer of several types: the element and the vector). Needs a rule of its own, for correlated types |
| **780** | open: a test of a field of a field (`k.h.a`) tells nothing of the next read |
| **781** | open: a method `f(x::N{L}) where {L}`, whose struct bounds `L`, has no check signature: "not yet: a check signature ()". With the bound repeated it passes. 8 entries of ODECore. The rule would be: a variable takes the bound that the struct states for its parameter |
| **782** | open: a splat and a union's split of a `Callable{A, Nothing}` give the function's own result, typed `Any` |
| **784** | open: `@info` in a package's own precompilation, and in a build's process, is refused: "left to dispatch: `shouldlog(::AbstractLogger, …)`" (`logs_build.jl`). There the check reads Base's own logging, in a session the build's replacement of it, so one body has two verdicts. It needs a declaration of Base's (`shouldlog`, `handle_message` at `AbstractLogger`), or the same replacements in both |
| **783** | open: a keyword or a field of the box read through the library's `_field_type_at` at open parameters (4 entries of ODECore) |

# Not checked

- Packages of the ecosystem; threads; packages precompiled apart whose methods meet.
- Whose the other causes on the path are is by reading, not by a control, but for 781 (a control program) and 671.
- The wrong acceptances named above are named, not refused: a build finds them at its types.

# The files

| File | What it is |
|---|---|
| `ordinary.jl` | this stage's twins; `mkrows.jl` writes 27 of them as the corpus rows CF1 to CF27 (`off.txt`: those the present check misses) |
| `effect.jl`, `effect_build.jl`, `rhs.jl` | 740: the probes, a closed build, ux1's right-hand side |
| `logs_build.jl` | `@info` in a checked module: passes in a session, refused in a build (784) |
| `attype.jl`, `attype_build.jl`, `attype_list.jl`, `without754.py` | 754: the probes, a closed build, the traits it reaches, the control |
| `path.jl`, `path.sh`, `causes.py`, `owners.py` | the path's modules: each entry's verdict; the faults; the entries by cause |
| `first.jl`, `compiled.py` | the first check in a session, and what it compiles |
| `mutants.py`, `mutants.sh` | the repairs broken on purpose |
| `expected.jl`, `expected/` | what gates n268 and n269 compare with |
| `twins.sh`, `load.sh`, `load.jl`, `judge.py`, `stage.sh`, `table.sh`, `probes.sh`, `ports.sh`, `portsr.sh`, `ops680.sh`, `later.sh`, `gates.sh`, `one.sh` | the earlier stages' scripts on this stage's trees |
