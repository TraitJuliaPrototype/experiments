# chk3: who answers for a later method (E-970)

**Builds.** julia 62d9fc68ef (`wt/ops-julia2`), read only. TraitWorld: branch `chk3` (`wt/chk3-tw`) 76fc0f6, off `chk2` 68f0c7b, which is "before"; stage `rep` (2c0ffdd) is merged. The engine is on, unless said.

**The question.** A fully typed package's pass must hold whatever another fully typed package adds. So each later method needs one who answers for it, where it is defined. The review of `chk2` (`writeup/reviews/2026-12-24-chk2.md`) shows two gaps:
- **711:** a method of a trait's operation at a type that is a member by a *family's* declaration (`iterate(::Vector{My})`, `length(::Ring{My})`) is held to nothing;
- **712:** right later methods are refused still, since the check of the caller sees them at some places and not at others.

With them: **716**, a membership that the trait's owner declares; and why the consumer's check passes `sum-addsum`.

# The rules

1. **A method of a trait's operation, at a type that is a member, is held to the contract where it is defined,** whoever declared the membership (711; `held!`). Every place of the contract counts:
   - its result, at the method's own types;
   - one method serves each call that the contract states (an ambiguity counts as none);
   - the equations and the operations at the type that read the function (`eltype`, `IteratorSize`);
   - the defaults that it replaces;
   - the iteration's state: some `iterate(c, s)` takes what `iterate(c)` hands on.
   - An operation of a contract has no keyword form, so there is none to hold.
2. **A change of what users may write, and the one rule of the design here that is new (finding 726):** at a type of another package's family, or of Julia's, the method also returns what the family's own method returns, where the contract says less.
   - The contract says nothing of an iteration's state. The callers of `Ring{T}` know that it is `Int`, by the family's method. So `iterate(::Ring{My})` with a state of its own is refused at its package, though the contract alone allows it.
   - Without this rule a caller's pass would rest on what no package is held to.
   - A type with another state is a type of its own, with its own declaration.
3. **"Whose method is this" is asked at one place** (712; `answers_for_itself`): a third package's, at a type of its own that the call does not name. No verdict of the caller's looks at it, loaded before or after. A plain package's method, which nothing holds, still counts.
4. **The memberships that count are those that no later package adds to** (716): the type's package's, the operation's owner's and Julia's.
5. **What another package's check left open is settled at the consumer, whosever the types are** (finding 725, item 4; `settled_at!`). No rule changed: this is what a named residual always claimed.

# What decides, written before the first change

*Nothing in this section is changed after the first run on a changed library.*

- **Every pair where all packages pass runs and builds ahead,** in both load orders: the review's tables (`../chk2-review/many1.jl`, `many2.jl`, `pairs1.jl`) and this stage's (`mine.jl`). A case that plain packages or two owners' methods make (`two-owners`, 713) is outside and listed.
- **Every right pair loads in both orders with the same verdicts.** A case of the tables that its author meant as right and is not is listed with the reason.
- **No right row lost:** the corpus with the engine on, the ports, comp's packages, the twins of `chk1`, `chk2`.
- **No wrong acceptance added** on the same files.
- **The library's load and ODECore's warm check within 3 %** of 68f0c7b, beside it on one node.
- **What would show the rule wrong:** it refuses a method that keeps its contract; it needs a list of functions; it needs to know which members a trait has; or a wrong method is refused at a package that did not write it.

# Results

## The criteria

| Criterion | Result |
|---|---|
| Every pair that passes runs and builds | **Met but for two cases,** both listed below: two plain owners' `promote_rule` (713, outside), and a direct `sort([nothing, nothing])` (finding 729) |
| Every right pair loads in both orders, the same verdicts | **The verdicts are the same in both orders for every right pair.** 34 of the rows that their authors meant as right are refused, in each order alike: reasons below |
| No right row lost | **Met:** corpus 442 of 457 (before 422 of 437; the 20 are this stage's), ports, comp and the twins as before, row by row |
| No wrong acceptance added | **Met.** Two fewer: `R:av-badget` (`hand.jl`), `ev-split` (`raise`) |
| Load | 189.4 ms against 189.9 ms (medians of 12, in turn, against 2c0ffdd) |
| ODECore, warm (three pairs in turn) | 4.67, 4.54, 4.60 s against 4.60, 4.55, 4.58 s: **0.7 % slower** |

**Not within 3 %, and no criterion:** ODECore's first check in a session, 16.7, 16.6, 16.7 s against 15.4, 15.3, 15.3 s (8 % slower). One run of 2c0ffdd, on a busier node, gave 16.2 s with 4.80 s warm: by that ratio the cost is this stage's, not `rep`'s.

**What would show the rule wrong:**
- It has no list of functions, and it asks for no list of members.
- It refuses methods that keep the contract alone, by rule 2: that is why rule 2 stands above as a rule.
- A wrong method refused at a package that did not write it: one kind is left, for undeclared functions (`ring-length` below, finding 732).

## The pairs

Each line of a log is one case in one load order, in a session of its own. **Hole:** all packages pass, the consumer too, and the call raises or does not build. **Right, refused:** some package of a right case is refused. **Order:** cases whose two orders give another answer.

| File | Hole, before → now | Right, refused | Right, passes and runs | Order |
|---|---|---|---|---|
| `many1.jl` | 4 → **2** | 24 → 14 | 3 → 13 | 4 → 2 |
| `many2.jl` | 2 (and 2 right ones that raise) → **0** | 14 → 14 | 12 → 14 | 2 → 0 |
| `pairs1.jl` | 0 → **0** | 6 → 2 | 2 → 6 | 12 → 4 |
| `mine.jl` | 10 → **0** | 21 → 2 | 38 → 57 | 25 → 2 |
| `settle.jl` (rule 5) | 9 → **1** | 2 → 2 | 19 → 19 | 0 → 0 |

`mine.jl` has 99 cases: a wrong method at each place of the contract with its right twin, at `Ring{My}`, `Vector{My}` and a package's own trait, reached by a loop, `collect`, `any` and a box; the owner's own mistakes; a trait's owner that declares; undeclared functions.

**Right, refused, and why** (in both orders alike):

| Case | Why |
|---|---|
| `ring-iterate-right`, `ring-any-right` | The consumer calls `Ring{My}(v)`, a constructor W wrote no line of, so W's check did not read it (finding 730). The later method itself is right and passes |
| `full:unit-right/open` | The generic package alone is refused: a declared function given `Type{Box{T}}` at an open `T` (finding 731) |
| `r3-*-any-state` (six) | W is refused at its own `iterate(b, i::Any)` |
| `right-any`, `right-show`, `right-prod`, `string-right` | The generic package is refused for its own line: `any` may give `missing`; `string` and `prod` at an open value have no declared result; a `BoolLike` condition |
| `right-sin` | Bounded by `AbstractFloat`, which is no trait |
| `right-clamp`, `maximum-max-right` | The method comes after `@implement`, which has already written or served it: the library's rule |
| `r2-decl-later-right` | A form of a declared function that only its owner may add (traits §6.8) |
| `ahead-ref`, `ahead-ref-state` | The generic function returns `Any` |
| `ahead-sum` | A method of a function of Base that is not public |

**Wrong, and refused at the consumer, not at the package that wrote the method:**
- **Undeclared functions:** `sum`, `sort`, `copy`, `reverse`, `Base.add_sum`, `size`. Nothing states what they give, so the consumer's check answers, at the types. That is the design, and the review's count shows why nothing more is held.
- **A plain package's method** (`r2-*-later-plain`), and two owners' (`two-owners`).
- **`own-none`:** a package declares its family a member and gives no method; its own check does not say so (finding 728).

**Another answer in the other order.** Every one of these is refused in both orders.
- `any-iterate-elem`, `in-equal`, `print-show`, `unique-hash`, `undecl-show`, `full:unit-wrong/open`: both packages are refused in both orders; my table names the first.
- `ring-length` (`many1.jl`): `length(::Ring{My})::String` where `Ring` is no member of a trait with `length`. Loaded before the generic package, that one is refused; loaded after, the wrong one is (finding 732). In `pairs1.jl` its second order loads the method before the family, which is no order.

## Why the consumer's check passed `sum-addsum`

`f(v::Vector{T})::T where {T<:FloatLike} = sum(v)` in W, `Base.add_sum(::My, ::My)::String` in L, `f(My[…])` in U.
- **W's check is right to pass:** it names `add_sum` at the bound among what the call rests on.
- **U's check has to settle that at `My`.** It read W's code at the call's types only where the call names a type *of U's own*. `My` is L's. So nothing settled it.
- **It was not one case.** Every residual was open at a third package's type, at the callee's own and at Julia's: `sort` in W, at a type of L's without `isless`, passed everywhere and raised (`settle.jl`, 9 lines). The mutant that puts the condition back (`settled-none`) loses CE17, CE18 and CE19.
- **Now** U reads the code of other packages at the types of its call, whosever they are. It stops at code that it has already found settled.
- **A raise counts** in a checked package's own code always; in Julia's code where the frame never returns, else it is named as before (it may stand on a branch no run takes).

## The earlier tests

- **The corpus:** engine on, 442 of 457, 13 expected failures, P1 and YK fail, as before. CE1 to CE20 are new, 20 of 20. Engine off, 347 of 457 (CE1, CE2, CE10, CE16, CE20 are T-247's).
- **The twins of chk1 and chk2** (1,950 rows): row by row as before, but `T:narrower` and `R:av-badget`, now refused as they must.
- **The probes, the ports, ops' ten programs:** as before, but `ev-split`, now refused as it must.
- **The random programs:** the same 5 wrong acceptances (`foldl(Int64, "12")`, `repr` twice, `split("12", +)`, `strip(nothing, "a")`).
- **A later module of eight members:** no kept verdict ended (`later`).
- **The standing test** (`table.sh`): PASS, 419 of 432.
- **The mutants:** 9 of 9 are caught, six by corpus rows, three by gate n263 (`logs/mutants-f2.log`).
- **Gate n263** (27 cases in their orders) passes here and fails on 2c0ffdd (17 of 27).
- **The full oracles** (`../oracle-runs/chk3/`), against `rep` and `rep2`: **no line that is not known.** (The corpus ran twice: `known.txt` lacked the five CE rows of T-247 in the first run. Their expected failure was in `rowdevs.json` before it; the rows' results are the same in both.) Gates 254 of 256 (n75 and n130, as before); the library's tests 27 of 28; Base's tests, the scan and the suites as before; the demonstrators' builds 0 errors, equal output.

## comp's whole test

One run on 76fc0f6, comp's packages as they stand and stage `ops`' copy with the original lines ("e2e", `../ops/e2e`). Logs: `logs/comp/`, `logs/e2e/`. Before: the same runs of `chk2` (`../chk2/README.md`).

| | Before (chk2) | Now |
|---|---|---|
| entries that pass: Uncertain, RingBuffers, SortedMaps, Numerics, TextTables, Lab | 63 of 63, 23 of 23, 31 of 33, 61 of 61, 46 of 52, 35 of 36 | the same; e2e the same |
| tests, of 94; pairs of packages, of 51; ten orders | all | all |
| Numerics' whole check after Uncertain, Lab, LateMember | 61 each | 61 each |
| its kept verdicts ended by each | 0 | 0 |
| its entries that no session holds | 3 | 3 |
| the smallest programs, `closed.jl`: errors | 0 (`pnb6` does not build) | the same |
| the program, errors of `--trim=safe` | 26 | 26 |
| load and first result; without the warnings' reports | 17.0 s; 0.46 s | **5.1 s**; 0.44 s (stage `rep`'s) |
| loops: window, decay, by `compiled_for` (ms) | 28.0, 60.2, 12.1 | 28.1, 56.5, 11.9 |

# What a user sees

- **At the method, in its own package:** ``iterate: result: Vector{My} is a member of Iterable{My} (`Tuple{typeof(Core.implements), …}`, TraitWorld.BaseTraits), and with this method it does not keep the contract: returns Union{Nothing, Tuple{String, Int64}}, outside the contract's Union{Nothing, Tuple{My, Any}}``.
- **By rule 2:** ``returns …, outside …, what the family's own method returns and its callers know``.
- **At the consumer,** where a function without a declaration fails at the types: ``go: no method: `f` calls `isless(::My, ::My)` ``.
- **At `@implement`** too, a state that no `iterate(c, s)` takes is refused, with or without a declared `iterstate` (finding 727).
- **A right method** for `Vector{My}` or `Ring{My}` ends nobody's pass, in either order.

# What it costs

- **The engine grows by 127 lines** (`bounds.jl`: 165 in, 38 out), the library's check by 30 (`check.jl`). Out: the consumer's old reading at its own types, and the second mode of `lacks_through!`.
- One question to the compiler more is allowed (`../ne8b/asks-allowed.txt`).

# Findings

| ID | What |
|---|---|
| **711, 712, 716** | repaired: rules 1 and 2, 3, 4 |
| **725** | the consumer's check settled a named residual only at types of its own: repaired, rule 5 |
| **726** | rule choice: a later method at another package's family returns what the family's method returns (rule 2) |
| **727** | rule choice: an iteration state that no `iterate(c, s)` takes is refused, also at `@implement` |
| **728** | open: a family declared a member without one of its methods is refused at the consumer, not at its owner (`own-none`) |
| **729** | open: a checked package's own `sort([nothing, nothing])` passes and raises. Julia's code at Julia's types is not asked, for lack of a rule that tells it from a raise on a branch no run takes |
| **730** | open: a checked package's type whose constructor is Julia's implicit one cannot be made by another checked package: "a method that its check did not read" |
| **731** | open: a call of a declared function at a type alone, `unit(Type{Box{T}})`, is refused at an open `T` |
| **732** | open: a wrong method of an *undeclared* function at another package's family is refused in both orders, but the package named depends on the order (`ring-length`): the module's own direct call reads Julia's result over all methods. What is left of 704 |

# Not checked

- Packages of the ecosystem; threads; packages precompiled apart whose methods meet (each case is a session of modules, in both orders).
- A method that keeps the contract's types and breaks its laws: only the laws' own tests see it.
- A plain package's later method is held to nothing, as before.
- Whose the 8 % of ODECore's first check are: that they are the compile time of the new code is likely, and no control shows it.

# The files

| File | What it is |
|---|---|
| `mine.jl`, `settle.jl` | the cases of rules 1 to 4, and of rule 5 |
| `load.sh`, `load.jl`, `judge.py` | each case and order in a session of its own; the judgement (`-v` names the cases) |
| `mkrows.py`, `rowdevs.json` | the corpus rows CE1 to CE20 |
| `mutants.py`, `mutants.sh` | the repairs broken on purpose |
| `twins.sh`, `stage.sh`, `table.sh`, `probes.sh`, `ports.sh`, `portsr.sh`, `ops680.sh`, `later.sh`, `gates.sh`, `one.sh` | the earlier stages' scripts on this stage's trees |
| `../gates/n263_composition.jl` | the gate |

Labels in `logs/`: `f2` the final library (`loadtime-f2.log` its load), `b` and `f2b` before (68f0c7b).
