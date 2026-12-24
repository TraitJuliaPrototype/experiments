# ops: what the number traits state (E-967, findings 678 to 680)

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
4. **It asks a member for nothing new.** Where Base's method gives the member the result, that is the one that serves. Where it gives none, `@implement` writes the operation from the others, **as a method at the member's own type**, in the declaring module.
   Never as a method at the set: that is finding 678.
5. **What needs an algorithm of its own is a trait below:** `Elementary <: FloatLike`, and code that needs `exp` says so in its bound.

**The alternatives, and why not:**
- *Everything every present member has* (the survey: Base's four floats have all 90 functions asked). It makes the four floats the definition, and shuts out every package's number: a fixed-point number has no `exp`, a dual number no `nextfloat`.
- *A default at the set for each,* as `max` has today. It is one line each, and finding 678.
- *Each member writes them all.* The rule of the smallest list, moved from the user of the trait to its members: about 20 one-line methods a type.

### The list (as built)

| Trait | Added | Written from |
|---|---|---|
| `Additive` | `-a` | `zero(a) - a` |
| `Arithmetic` | `one(T)` | `one(zero(T))` |
| `Bounded` | `typemin(T)`, `typemax(T)` | `typemin(zero(T))` (not possible for a type with no `zero`: the member writes it) |
| `IntegerLike` | `n + a`, `n - a`, `n * a`; `a < b`; `a < n`, `n < a`, `a <= n`, `n <= a`; `abs(a)`, `iszero(a)` | `oftype(a, n)`, the order |
| `FloatLike` | `+ - * /` with an `Int` on either side; `<`, `<=` with an `Int` on either side; `max(a, n)`, `min(a, n)`; `iszero`, `isfinite`, `isinf`, `inv`, `sign`, `float`, `hypot(a, b)`; `eps(T)`, `typemax(T)` | `oftype(a, n)`, `isnan(a - a)`, `zero`, `one`, `sqrt`, `abs` |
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

- **Base only states the new operations; it defines a method for none but `<` of two integers and `hypot`, at a box.** With kept forms' methods of `+ * /` in Base, `hasmethod(+, Tuple{Int, Any})` was no constant any more, and one of Julia's inference tests failed. The forwarders for boxes are the library's
  (`src/BaseTraits.jl`). So `base/declared.jl` has the contracts, `Elementary` with its members and its forwarders, five members of `Comparable`, and four methods fewer.
- `clamp` left the list (above).

# What was found

Heads: julia `ops` d571894a89 (off 989ee30f56; `base/declared.jl` alone), TraitWorld `ops` 6771fe5 (off a431829). "Before" is 989ee30f56 with a431829. Standby nodes shared with other jobs; one run where no number of runs is given.

## Against the criterion

| | Before | After | Criterion | |
|---|---|---|---|---|
| F / (D + R) | 91 / 149 = 0.61 | **69 / 149 = 0.46** | near 0.40 or lower | **missed** |
| assumptions | 31 | **15** | at most 15 | met, with nothing to spare |
| load of the library, median of 15 | 210.0 ms | 216.3 ms (+3.0 %) | at most +3 % | at the limit; the work is **+1.5 %** (below) |
| ports, demonstrators | | none refused that passed | none | met |
| plain code | | no other result, nothing ended | as before | met |

**By the criterion as written, it is not worth it: one of five is missed.** The forecast of `../comp/README.md` was 60 / 149 = 0.40. The nine rewrites between:
- **7 are a `Float64` factor beside the number** (`0.5 * x`), which clause 3 keeps out. Without them the ratio is 62 / 149 = 0.42.
- **2 moved to another cause:** `Measurement(eps(T))` and `Measurement(typemax(T))`. The trait now states the operation, but the constructor's call is ambiguous with Base's.

The other 60 have nothing to do with the number sets. What it does carry is in the next table.

## The five packages with their original lines (`e2e/`, a copy; `logs/e2e/`)

| | Entries that pass, before | After | Assumptions, before → after |
|---|---|---|---|
| Uncertain | 59 of 59 | 73 of 73 | 20 → 6 |
| RingBuffers | 23 of 23 | 23 of 23 | 2 → 2 |
| SortedMaps | 31 of 33 | 31 of 33 | 4 → 4 |
| Numerics | 61 of 61 | 61 of 61 | 3 → 1 |
| TextTables | 46 of 52 | 46 of 52 | 2 → 2 |
| Lab (the program's module) | 27 of 28 | 29 of 31 | 0 |

- The added entries of Uncertain and Lab are the operations `@implement` wrote for their own numbers. The one new entry that does not pass is one of those, `eps(::Type{Dual})`: finding 680.
- The packages' tests pass in all three arms, 94 of 94 each; the program prints what the plain one prints. Of the pairs, two cases differ in the text of a `MethodError` that the plain packages raise too.

## The ports, the engine on

| | Before | After |
|---|---|---|
| arch2's `Statistics` as written | 17 pass, 2 refused, 32 not yet, of 51 | **45, 2, 4** |
| `Statistics` with its repairs | 45, 2, 4 | the same |
| Counters | 20 of 24 pass | 21 of 24 |
| Heaps, TOML | 7 / 2 / 0; 23 / 1 / 0 | the same |
| ODECore, TableCore | 100 / 13 / 50 of 163; 13 / 4 / 4 | the same |

**`Statistics` as written is the clearest gain:** it now gets what its repairs got it.

## The flag's evidence, on d571894a89

- **Dispatch and results:** `plain_results.jl`, 8,251 signatures of Base's exported functions: none with another result, 4 only before (the four methods at the set).
- **Base's tests:** subtype 317568 / 43, core 7354041 / 7, ambiguous 153 / 6 / 3, worlds 161, inline 358 / 4, inference 1846 / 10; `detect_ambiguities(Base)` 4. The failures of `ambiguous` and the 4 are 989ee30f56's (finding 304).
- **Instances ended by a load** (`ended.jl`):

| Loaded | Before | After |
|---|---|---|
| TraitWorld, after ten plain packages | 2 | 2 |
| `OpsSub`, a trait under `FloatLike` that states nothing | **151** | **0** |
| TraitTables, TraitCSV, TraitDifferentialEquations, TraitMakie, after TraitWorld | 0 each | 0 each |
| FixedPointNumbers, IntervalArithmetic, Unitful, StaticArrays, ForwardDiff, Distributions | 73, 7, 0, 0, 0, 26 | the same |
| TraitWorld after these six | 6 | 6 |
| the six after TraitWorld (which ends 4) | 71, 7, 7, 0, 0, 26 | the same |

- **Size and start:** `sys.so` 229.37 → 229.56 MB, `sysbase.so` 220.20 → 220.50 MB, `sysfacts.so` 319.26 → 319.72 MB. Julia's start is 435.2 → 435.6 million instructions (+0.1 %).
- **A type under `AbstractFloat` without an operation** stays legal and is no member (gate n259).

## What it costs

- **Load.** `loadtime.sh`, 15 runs, medians: TraitWorld 210.0 → 216.3 ms, TraitTables 197.9 → 203.9, TraitCSV 229.8 → 237.8 (+3.5 %), TraitDifferentialEquations 508.3 → 519.7, TraitMakie 393.1 → 396.5.
  - Wall time does not settle it. In that run Julia's bare start was 5 % slower after; in `instr.sh`'s 20 runs on another node the after arm was 6 to 8 % *faster*, at the same instructions for the start. The images' placement differs, not the work.
  - So the instructions: the load of the library takes 1,255 → 1,273 million, **+1.5 %**.
- **A member** gets up to 29 small methods, which its module's check reads as entries.
- **Boxes without the library** lose nothing (`box.jl`, both trees): `abs2` and `^` of a `Dynamic{FloatLike}` raised before too, only later.

## Who can no longer be a member

- **`FloatLike`, `IntegerLike` and the others: nobody by the added operations.** What a member lacks is written from what it had to have already.
- **`Elementary`: every number without all eight functions.** `Measurement{Dual}` is `FloatLike` and not `Elementary`.
- **An order of definitions is asked for:** a member's own method of a derived operation comes before its `@implement`. After it, the method overwrites the derived one, which Julia refuses in a package's image.

## Details of what `@implement` writes (my choices)

- Base's untyped methods of `<` and `<=` beside an `Int`, and of `max` and `min`, do not count as the member having the operation: the first gives a wrong answer, the second loses a `NaN`.
- For a member under `Real`, `max` and `min` stay Base's, which lose a `NaN`, as in plain code.
- A family (`Pair2{T}`) without a promotion rule of its own with `Int` gets the mixed operations written.
- Operations at the type are written only where `zero(T)` exists.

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
- **T-200:** row N13 of the corpus (`typemax(a) - a` at `All{IntegerLike, Bounded}`) now passes with the engine on; it stays an expected failure with the engine off. N14 stays.

## Gates and oracles

- **Gate n259** (`../gates/n259_number_operations.jl`) passes. Gates: 249 of 250; n75 fails as before (finding 289). n102 and n104 changed with the sets' lists.
- The library's tests: 27 of 28 files; `declsigs.jl` as before (309). The demonstrators' suites: as before (E-373).
- The corpus: engine off 306 of 383 and 77 expected failures; engine on 369 and 12 (before 368 and 13), P1 and YK fail as before.
- The four demonstrators' trimmed builds: 0 errors, the same output and pictures.

## Not checked

- The oracles `scan`, `record` and `sagc`; the full run after chk1's merge.
- The two traits that rounding and division would make are not built, so their gain is not measured.
- What the derived operations cost at run time, and their accuracy but for the laws' samples.
- Compile time in a session.
- Number packages other than the six above.

## Running it

- `tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash one.sh <program.jl> <label>`, with `JT=` and `LIB=` for the trees: `have.jl`, `use.jl`, `base-covers.jl` (the survey), `own-number.jl`, `warned.jl`, `warned-load.jl`.
- `ended.sh`, `loadtime.sh`, `instr.sh`, `e2e/check.sh`, `e2e/same.sh`: the first lines say how. `python3 e2e/changes.py`: the counts of F, D, R, A.
