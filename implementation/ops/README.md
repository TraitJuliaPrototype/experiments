# ops: what the number traits state (E-967, findings 678 to 680, 690 to 695)

- **Why:** finding 666 of `../comp/README.md`: `FloatLike` leaves out operations that ordinary numeric code uses. That caused 31 of the 91 forced rewrites of the five packages and 16 of their 31 assumptions.
- **Where the sets live:** `Additive`, `Arithmetic`, `Comparable`, `Bounded`, `IntegerLike` and `FloatLike` are Julia's own (`base/declared.jl`, `_base_trait!`), not the library's: GT-37 put them there. The library re-exports them.
- **Heads before:** julia 989ee30f56 (`wt/ftb-julia2`), TraitWorld a431829 (`wt/chk1-snap`), experiments bad9b6a0.

## The question and the criterion, written before anything was built or run

*Nothing between this line and the next heading is changed after the first run.*

1. Which operations should the traits state, by which rule, and which type can then no longer be a member?
2. With the original lines of the five packages put back where the traits carry them: do they pass, and what does the longer list cost?

**It is worth it only if all of these hold:**
- F / (D + R) near 0.40 or lower (before: 0.61);
- at most 15 assumptions (before: 31);
- the library loads no more than 3 % slower;
- no port and no demonstrator is refused that passed: arch2's ports, `ODECore`, `TableCore`, the four builds;
- for plain code, the flag below: nothing dispatches, infers, or is invalidated otherwise than at 989ee30f56.

## The proxy: what the library could do alone (before any Julia change)

`proxy/OpsMixed`, `proxy/OpsElementary`: traits of the library's kind under Base's `FloatLike`, each stating the missing operations of Base's functions. `ended.jl` loads ten plain packages
(CSV, DataFrames, Distributions, StaticArrays, Unitful, IntervalArithmetic, …), runs them, then loads the proxy and counts the plain instances it ends (`logs/ended-proxy*.log`; about 155,500 alive).

| Loaded | Ended | By |
|---|---|---|
| TraitWorld | 2 | a kept form of `Callable` (both reflection of Base's) |
| `OpsSub`: a trait under `FloatLike` that states **nothing** | **151** | the membership "`Sub` lies in `FloatLike`" |
| `OpsMixed` after it: 21 operations | 31 | `clamp` at a kept form, alone; the other 20 operations end none |
| `OpsElementary` after it: 14 functions | 0 | |

- **GT-37's cause is small here.** `+ - * / < <=` have so many methods that plain code at an abstract number has no edge to them. `clamp` has few.
- **The large number is another cause, and it is there today** (finding 678). `FloatLike` has four defaults that are methods at the set: `max`, `min`, `abs2`, `^`. So plain `max(::Integer, ::Integer)` asks whether an `Integer` may be a `FloatLike`,
  and keeps the answer "no". Every trait declared under `FloatLike`, by any package, ends that answer: `extrema(::Vector{<:Integer})`, and through it DataFrames' `sortperm` and `combine`.
  So a default at the set on a function that plain code uses at abstract numbers is a debt that the next package pays.
- **What the proxy does not model:** the declarations in the image; Base's own code checked against them; the order of the new methods beside Base's; a session whose code was compiled with the new methods already there.

## The rule

*Written after the survey and the proxy, before the build.*

1. **A trait states what its other operations determine.** The operation can be written from what the trait already states, and what is written is the operation's meaning: `x / n` is `x / oftype(x, n)`, `iszero(x)` is `x == zero(x)`, `-x` is `zero(x) - x`.
2. **It is in use:** one of the five packages' 31 rows or 16 assumptions, or at least 8 methods in the survey (`use.jl`: 4,118 methods on a number, counted once for each kind of argument, in Base, the standard libraries and 19 packages). A binary operation enters with its mirror.
3. **Its result holds at every present member** (`have.jl`), as `Self`, `Bool`, or the trait.
4. **It asks a member for nothing new.** For each operation, the method table and `promote_type(S, Int)` give one of three answers at the member, never inference:
   - **write it:** no method, or only one of Base's that the list names as no answer. `@implement` writes the operation from the others, **as a method at the member's own type**, in the declaring module. Never as a method at the set: that is finding 678;
   - **it serves:** a method of a package's, always; or one of Base's that gives the member;
   - **an `ImplementError`:** Base's method promotes, and the owner's promotion with `Int` leads to another type (`Float64`). It names the operations, the promotion and the fix.

   At a type that the declaring package does not own nothing is written: what is missing is the error. A set that such a type is in already asks nothing again, so a package's trait below `FloatLike` takes `Float16`.
5. **What needs an algorithm of its own is a trait below:** `Elementary <: FloatLike`, and code that needs `exp` says so in its bound.

**The alternatives, and why not:**
- *Everything every present member has* (the survey: Base's four floats have all 90 functions asked). It makes the four floats the definition, and shuts out every package's number: a fixed-point number has no `exp`, a dual number no `nextfloat`.
- *A default at the set for each,* as `max` has today. It is one line each, and finding 678.
- *Each member writes them all.* The rule of the smallest list, moved from the user of the trait to its members: about 20 one-line methods a type.

### The list (as built)

`src/derive.jl` of the library has one row for each operation: the text that is written, and what each of Base's methods says at a member (it is no answer; it is one; it promotes). Gate n259 fails where Base gains a method that no row names.

| Trait | Added | Written from |
|---|---|---|
| `Additive` | `-a` | `zero(a) - a` |
| `Arithmetic` | `one(T)` | `one(zero(T))` |
| `Bounded` | `typemin(T)`, `typemax(T)` | `typemin(zero(T))` (not possible for a type with no `zero`: the member writes it) |
| `IntegerLike` | `n + a`, `n - a`, `n * a`; `a < b`; `==`, `<`, `<=` with an `Int` on either side; `abs(a)`, `iszero(a)` | `oftype(a, n)`, the order |
| `FloatLike` | `+ - * /` with an `Int` on either side; `==`, `<`, `<=`, `max`, `min` with an `Int` on either side; `iszero`, `isfinite`, `isinf`, `inv`, `sign`, `float`, `hypot(a, b)`; `eps(T)`, `typemax(T)` | `oftype(a, n)`, `isnan(a - a)`, `zero`, `one`, `sqrt`, `abs` |
| `Elementary <: FloatLike` (new; Base's, exported by the library: finding 679) | `exp`, `expm1`, `log`, `log1p`, `log10`, `sin`, `cos`, `tanh` | nothing: the member's own |
| `Comparable` | members `String`, `SubString{String}`, `Char`, `Symbol`, `Bool` | they have both operations and keep both laws |

**Out, and by which clause:**
- `0.5 * x` (**3**): a `Float32` times a `Float64` is a `Float64`. `oftype(x, 0.5) * x` stays. `x < 0.5` (**1**): Base compares exactly, and `x < oftype(x, 0.5)` rounds first.
- `x / n` for integers (**3**): `Int / Int` is a `Float64`, `BigInt / Int` a `BigFloat`.
- `floor`, `round`, `trunc`, `floor(Int, x)`, `isinteger`, `div`, `rem`, `mod` (**5**): each an algorithm of its own, and in use (8 to 39 methods). They would be two more traits below. Not built.
- `Float64(x)`, `Int(x)` of a float (**1**): a dual number refuses the first on purpose.
- `oneunit`, `real`, `conj`: `one(x)` and `x` say the same for a member. `iszero` at `Arithmetic` (**3**): a symbolic number's `==` is no `Bool`.
- `clamp(x, 0, 1)` beside `Int`s: a kept form's method of `clamp` ends 31 plain instances (the proxy), and without one a box gives an `Int` where the trait says `Self`. `clamp(x, zero(x), one(x))` stays.
- `x ^ y`, `atan(x, y)`, `muladd`, `copysign`, `nextfloat`, `floatmin`: below the threshold as calls on two values known by a bound.

## The flag: a change that touches Base (written before the build)

`base/declared.jl` only. **What changes for Julia without a library:**
- the contracts of six sets get entries, which only fully typed code reads (traits §6.5);
- forwarding methods at the kept forms, `Core.Dynamic{<:X}` and `Core.Compiled{<:X}`, of `+ - * / < <=`, `isfinite`, `isinf`, `inv`, `sign`, `float`, `abs2`, `^`; none for a function with an untyped method that serves a box already (`clamp`, `iszero`);
- **four methods fewer:** `max`, `min`, `abs2`, `^` at `FloatLike`;
- five more members of `Comparable`.

| Guarantee for plain code | Where it could break | What shows it |
|---|---|---|
| [facts §2.1, G1; §13.1](../../../../writeup/reference/facts.md): plain code keeps its inference, dispatch, results | a kept form's method is one more candidate at an abstract argument: a call with 3 candidates has 4, and Julia's inference gives up | `plain_results.jl` (../ft3) over every method of Base's exported functions, against 989ee30f56; Base's tests |
| §13.1: its invalidation | a load adds methods or memberships that end its code | `ended.jl`, at the loads of the library, the demonstrators' packages and plain number packages |
| a plain package's own number type: no method refused, reported or ambiguous | a new method at a set or a kept form beside `Base.:/(a::Mine, b::Number)` | `detect_ambiguities(Base)` at most 4; ForwardDiff, Unitful, IntervalArithmetic, FixedPointNumbers loaded in both orders |
| a type under `AbstractFloat` that lacks an operation stays legal | only if membership followed from `AbstractFloat`; it does not: members are named types | a case in gate n259 |



### What the build changed in the flag

- **Base only states the new operations; it defines a method for none of them.** With kept forms' methods of `+ * /` in Base, `hasmethod(+, Tuple{Int, Any})` was no constant any more, and one of Julia's inference tests failed. The forwarders for boxes are the library's
  (`src/BaseTraits.jl`). So `base/declared.jl` has the contracts, `Elementary` with its members and its forwarders, five members of `Comparable`, and four methods fewer.
- `clamp` left the list (above).

# What was found

- **Heads:** julia `ops` 62d9fc68ef (on `next` 1304891346; `base/declared.jl` alone), TraitWorld `ops` 5e32228 (on `unified` 71dd6f4).
- **"Before"** is 1304891346 with 71dd6f4, but where a cell names a431829 (that library with julia 989ee30f56), and for F / (D + R) and the assumptions, which are counted from `../comp`'s sources.
- Standby nodes shared with other jobs; one run where no number of runs is given.

## Against the criterion

| | Before | After | Criterion | |
|---|---|---|---|---|
| F / (D + R) | 91 / 149 = 0.61 | **69 / 149 = 0.46** | near 0.40 or lower | **missed** |
| assumptions | 31 | **15** | at most 15 | met, with nothing to spare |
| load of the library, median of 15 | 182.3 ms | 186.8 ms (+2.5 %) | at most +3 % | met; packages on it load up to 4.9 % slower (below) |
| ports, demonstrators | | none refused that passed | none | met |
| plain code | | no other result, nothing ended | as before | met |

**By the criterion as written, it is not worth it: one of five is missed.** The forecast of `../comp/README.md` was 60 / 149 = 0.40. The nine rewrites between:
- **7 are a `Float64` factor beside the number** (`0.5 * x`), which clause 3 keeps out. Without them the ratio is 62 / 149 = 0.42.
- **2 moved to another cause:** `Measurement(eps(T))` and `Measurement(typemax(T))`. The trait now states the operation, but the constructor's call is ambiguous with Base's.

The other 60 have nothing to do with the number sets. What it does carry is in the next table.

## The five packages with their original lines (`e2e/`, a copy; `logs/e2e-merged/`)

Side by side on the merged heads, by `e2e/side.sh`: the packages of `../comp` at `unified`, these at `ops`.

| | Entries that pass, `unified` | `ops` | Assumptions, `unified` → `ops` |
|---|---|---|---|
| Uncertain | 59 of 59 | 63 of 63 | 20 → 6 |
| RingBuffers | 23 of 23 | 23 of 23 | 2 → 2 |
| SortedMaps | 31 of 33 | 31 of 33 | 4 → 4 |
| Numerics | **60 of 61** | **60 of 61** | 3 → 1 |
| TextTables | 46 of 52 | 46 of 52 | 2 → 2 |
| Lab (the program's module) | 27 of 28 | 34 of 36 | 0 |

- **Numerics is refused in both, by stage chk1's check: finding 695.** It passed 61 of 61 with the check before that stage. It is a strict module, so it does not load, nor does Lab. `side.sh` lets the two warn instead, in copies; the table is of those.
- **F / (D + R) is counted from the sources** (`e2e/changes.tsv`), so 695 does not show in it: 69 / 149 and 15 assumptions, one of which (`rolling(mean, items, n)`) the check now refuses.
- **`==` beside an `Int`, and `max(n, a)`, change no count:** no rewrite and no assumption was for them, and Uncertain's and Lab's numbers promote, so nothing more is written there.
- The added entries of Uncertain (4) and Lab (8) are what `@implement` wrote for their numbers. The one of them that does not pass is `eps(::Type{Dual})`: finding 680.
- The packages' tests pass in all three arms, 94 of 94 each; the program prints what the plain one prints. Of the pairs, two cases differ in the text of a `MethodError` that the plain packages raise too.

## The ports, the engine on

| | Before the stage | After |
|---|---|---|
| arch2's `Statistics` as written | 17 pass, 2 refused, 32 not yet, of 51 (a431829) | **45, 2, 4** |
| `Statistics` with its repairs | 45, 2, 4 (a431829) | the same |
| Counters | 20 of 24 pass (a431829) | 21 of 24 |
| Heaps, TOML | 7 / 2 / 0; 23 / 1 / 0 (a431829) | the same |
| ODECore, TableCore | 88 / 25 / 50 of 163; 13 / 4 / 4 (71dd6f4) | the same |

**`Statistics` as written is the clearest gain:** it now gets what its repairs got it.

## The flag's evidence, on 62d9fc68ef

- **Dispatch and results:** `plain_results.jl`, 8,251 signatures of Base's exported functions: none with another result, 4 only before (the four methods at the set).
- **Base's tests:** subtype 317568 / 43, core 7354041 / 7, ambiguous 153 / 6 / 3, worlds 161, inline 358 / 4, inference 1846 / 10; `detect_ambiguities(Base)` 4. All as at 1304891346 (finding 304).
- **Instances ended by a load** (`ended.jl`):

| Loaded | Before | After |
|---|---|---|
| TraitWorld, after ten plain packages | 2 (a431829) | 2 |
| `OpsSub`, a trait under `FloatLike` that states nothing | **151** (a431829) | **0** |
| `OpsElementary`, the proxy with 14 functions and Base's floats as members | 0 (a431829) | 0 |
| TraitTables, TraitCSV, TraitDifferentialEquations, TraitMakie, after TraitWorld | 0 each | 0 each |
| FixedPointNumbers, IntervalArithmetic, Unitful, StaticArrays, ForwardDiff, Distributions | 73, 7, 0, 0, 0, 26 | the same |
| TraitWorld after these six | 6 | 6 |
| the six after TraitWorld (which ends 4) | 71, 7, 7, 0, 0, 26 | the same |

- **Size and start:** `sys.so` 229.10 → 229.59 MB, `sysbase.so` 220.01 → 220.55 MB, `sysfacts.so` 317.07 → 317.82 MB. Julia's start is 434.4 → 435.6 million instructions (+0.3 %).
- **`==` ends nothing:** Base has kept forms' methods of it already, by `Equatable`, which serve a box beside an `Int`. Only the contracts state it.
- **A type under `AbstractFloat` without an operation** stays legal and is no member (gate n259).

## What it costs

- **Load.** `loadtime.sh`, 15 runs, medians: TraitWorld 182.3 → 186.8 ms (+2.5 %), TraitTables 170.7 → 179.1 (+4.9 %), TraitCSV 197.0 → 204.6 (+3.9 %), TraitDifferentialEquations 457.1 → 456.6 (-0.1 %), TraitMakie 338.0 → 351.9 (+4.1 %).
  - The instructions of the library's load, 20 runs (`instr.sh`): 1,253 → 1,281 million, **+2.2 %**. Nothing more is compiled at a load; there are more methods.
  - The criterion speaks of the library. The packages on it are above 3 %, by 5 to 14 ms.
- **A member** gets up to 32 small methods, which its module's check reads as entries.
- **Boxes without the library** lose nothing (`box.jl`, both trees): `abs2` and `^` of a `Dynamic{FloatLike}` raised before too, only later.

## Who can no longer be a member

- **`FloatLike` and `IntegerLike`: a type whose promotion with `Int` leads to another type,** until its owner changes the rule or writes the operations. Such a member was accepted before, and `x + 1` was a `Float64` where the set says the member.
- **`Elementary`: every number without all eight functions.** `Measurement{Dual}` is `FloatLike` and not `Elementary`.
- **A foreign type that lacks an operation** (below, "What a pirate may do").

## What a user sees

- **The owner's promotion leads elsewhere:**
  `S cannot be a member of FloatLike - the promotion of S with an Int is Float64 (promote_type), so Base's methods, which promote, give a Float64 where the set states the member: +(::S, ::Int64) … fix: a promote_rule to the member, or these at S and Int, before @implement or in its block`
- **A method of the owner's that serves a part of the member** and would tie with the written one: an error that names it.
- **An own method after `@implement`, at a written operation:**
  `a method is refused: … @implement FloatLike W has written hypot(::W, ::W) from the member's other operations: a later method would replace it. fix: define hypot(a::W, b::W) before @implement, or in its block`
  It takes the place of Julia's "Method overwriting is not permitted". A method for less than the member, or one that is less specific, is as before.
- **What a pirate may do** (traits §12.1, §12.2):
  - declare a membership where nothing is missing, warned as before, refused in strict mode;
  - where something is missing: an `ImplementError` with the list. The type's owner declares it, in its package or an extension; or a type of one's own holds one;
  - define the missing methods itself first, as plain piracy, and then declare: the membership no longer hides it.
  - The owner of a trait below the sets is held to the same: at a foreign type that is in the set already nothing is asked again; at another, the list is the error.

## Details of what `@implement` writes (my choices)

- **Base's `max` and `min` of two members never count,** also under `Real` and `AbstractFloat`: they lose a `NaN` or the zero's sign at a package's number. So every member of `FloatLike` that has none of its own gets them.
- **Base's `sign`, `^`, `hypot` and `one(T)` never count:** `sign(Inf)` is `NaN`; `x ^ -1` raises; `hypot` asks for `floatmin`; `one(T)` is `convert(T, 1)`. `float` counts under `AbstractFloat` alone.
- `-a` of a `FloatLike` is `a * (zero(a) - one(a))`, so that `-(0.0)` is `-0.0`.
- Operations at the type are written only where `zero(T)` exists.
- A family is asked at one shared variable, and its promotion at one of its types.

**Where a written operation differs from what Base's floats give, on purpose** (all others agree at `NaN`, `±Inf`, `±0.0`, and `typemin` and `typemax` of `Int`; the laws and gate n259 test it):
- **A comparison beside an `Int` is the exact order where `oftype(a, n)` is exact.** `16777216f0 < 16777217` is true for a `Float32`, and false for a member that holds one.
- **For a package's integer, an `Int` that is no value of the member raises** (`InexactError`), in `==`, `<`, `<=` and in `+ - *`; at `Int8` the comparison answers.
- `x ^ n` is by repeated squaring: its rounding error grows with `n`. `hypot` is within 2 ulp.
- `-a` keeps `zero(a) - a`, so `0.0` at `0.0`, where `@implement Additive S` stands before `@implement FloatLike S`.
- `isequal(a, n)` is `==` in Base, so a member's `hash` must agree with the `Int`'s. The laws test it; a wrapper with the default `hash` fails there.
- `one(T)`, `eps(T)` and `typemax(T)` raise at a box, as before.

## Point 2: an operation at the type in `@trait`

**Nothing stood against it but the parser of the block; it is built** (`src/trait.jl`): `unit(::Type{Self})::Self`, with a member's method, a block's method, `by`, and an error that names the missing one. No rule of `reference/traits.md` changes; its text says the form for Base's sets only, which the catch-up widens.
- No default can stand at such an operation; `@trait` says so.

## Point 3: `Comparable`

`String`, `SubString{String}`, `Char`, `Symbol`, `Bool` are members by the same rule: they have both operations, Base's own methods give them, and the laws hold over the samples. Clause 4 costs them nothing.

## Findings

- **678: a default at a set, on a function that plain code calls at abstract numbers, makes that code rest on the set's members.** `max`, `min`, `abs2`, `^` at `FloatLike`: any trait declared under it, even an empty one, ended 151 of about 155,400 plain instances.
  Repaired here for Base's sets, by the rule's clause 4. A package's own trait can still do it to its users; a default in `@trait` on a function of Base's is where to look. No tool for that is built.
- **679: 16 false warnings at each load of a package that declares a trait under both `Equatable` and `Comparable`,** so under `FloatLike` or `IntegerLike` too. Older than this stage (`logs/warned-load-before.log`). None of the calls is ambiguous: `warned.jl`, 162 of 162 right.
  - Cause: `membership_ambiguities` in `src/gf.c` asks at the trait itself, and accepts only one method that covers the whole overlap; here two together do.
  - Proposal: ask whether the methods together cover it. A change of the runtime, so not made. **It blocks a library's own trait below `FloatLike` from loading quietly;** that is why `Elementary` is Base's.
- **680: in a fully typed module that owns a concrete number, the owner's `zero(Dual)` is "not yet",** as code given to a function "that no check read whole" (`bounds.jl`, `asks!`): the type is taken for code, by its default constructor. So a derived `one(T)`, `eps(T)`, `typemax(T)` is refused where the owner did not write it.
  - Until then the owner writes the three at the type (`own-number.jl`, case D).
  - Proposal, tried in a copy only: an argument is not asked about where every method called declares exactly this type there (`zero(::Type{Dual})`), for that method was read at it. `proxy/finding680.diff`. With it: `own-number.jl`'s four cases pass, Lab 30 of 31, Uncertain 73 of 73, and the corpus with the engine on is unchanged (369 pass, 12 expected failures).
  - Not examined: such a method of a package that is not itself checked.
- **695 (stage chk1's; on `unified` too): the check refuses `@assume rolling(mean, items, n)::Vector{T}`** at an open `T` (Numerics, line 94), as "another package's undeclared function at an open value". An assumption that hands a function on keeps the faults of the call (658).
  But `rolling` is a checked package's, and takes the function as `Callable{Tuple{RingBuffer{T}},R}`, which is the message's own advice.
  - I found no spelling that passes: a closure with a declared result is refused; so is the loop written in the module, for `RingBuffer{T}(n)` is the other package's function too.
  - Not examined in `bounds.jl`, which is chk2's.
- **T-200:** row N13 of the corpus (`typemax(a) - a` at `All{IntegerLike, Bounded}`) now passes with the engine on; it stays an expected failure with the engine off. N14 stays.

## After the review

[The review](../ops-review/REVIEW.md) kept the rule and asked for five repairs. Its programs on the repaired build: `../ops-review/logs/*-r1*.log`.

| | Repair | What shows it |
|---|---|---|
| 690 | asked at one shared variable; an owner's own method always wins | `own.jl`; n259, "the owner's own method" |
| 691 | decided by the method table and `promote_type` | the 20 shapes: `S` and `S{V}` get the same list and the same values, 7 pairs written, 3 (promotion to `Float64`) refused |
| 692 | `max`, `min` by `isless`; `x ^ typemin(Int)`; the laws test the edges | `rule.jl`; `check_laws` |
| 693 | `==` beside an `Int`, `max(n, a)`, `min(n, a)` are stated | `eq.jl`: `x == 0` is true at a member's zero |
| 694 | nothing is written at a foreign type | `pirate.jl`; `pirate2.jl`: with the 32 methods its own, the declaration stands |

An own method after `@implement` is refused with its fix (`pkgload.jl`, OwnAfter). `bad680.jl`: all ten refused, as before, for 680 is not repaired here.

## Gates and oracles (`../oracle-runs/ops2`)

- **All nine oracles stand as `unified`'s** (`../oracle-runs/chk1`). Gates 250 of 252: n75 and n130 are known (289, 670). The library's tests 27 of 28 (`declsigs.jl`, 309). Corpus, engine off: 319 of 413, 94 expected failures. Suites, `scan`, `record`: the known lines. The four trimmed builds: 0 errors, the same output. `sagc`: 0.
- The corpus with the engine on: **399 of 413, 12 expected failures** (`unified`: 398 and 13; the one is N13). P1 and YK fail as before.
- **Gate n259** passes. n102 and n104 changed with the sets' lists.

## Not checked

- The two traits that rounding and division would make are not built, so their gain is not measured.
- What the derived operations cost at run time.
- Compile time in a session.
- Number packages other than the six above. That a real one is refused for its promotion with `Int` is possible; none of these declares a membership.
- The promotion of a family that differs between its types: it is asked at one.
- `typed` Numerics and Lab as strict modules, while 695 stands.

## Running it

- `tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash one.sh <program.jl> <label>`, with `JT=` and `LIB=` for the trees: `have.jl`, `use.jl`, `base-covers.jl` (the survey), `own-number.jl`, `warned.jl`, `warned-load.jl`.
- `ended.sh`, `loadtime.sh`, `instr.sh`, `e2e/check.sh`, `e2e/same.sh`, `e2e/side.sh`: the first lines say how. `python3 e2e/changes.py`: the counts of F, D, R, A.
