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

### The list

| Trait | Added | Written from |
|---|---|---|
| `Additive` | `-a` | `zero(a) - a` |
| `Arithmetic` | `one(T)` | `one(zero(T))` |
| `Bounded` | `typemin(T)`, `typemax(T)` | `typemin(zero(T))` (not possible for a type with no `zero`: the member writes it) |
| `IntegerLike` | `n + a`, `n - a`, `n * a`; `a < b`; `a < n`, `n < a`, `a <= n`, `n <= a`; `abs(a)`, `iszero(a)` | `oftype(a, n)`, the order |
| `FloatLike` | `+ - * /` with an `Int` on either side; `<`, `<=` with an `Int` on either side; `max(a, n)`, `min(a, n)`, `clamp(a, n, n)`; `iszero`, `isfinite`, `isinf`, `inv`, `sign`, `float`, `hypot(a, b)`; `eps(T)`, `typemax(T)` | `oftype(a, n)`, `isnan(a - a)`, `zero`, `one`, `sqrt`, `abs` |
| `Elementary <: FloatLike` (new, the library's) | `exp`, `expm1`, `log`, `log1p`, `log10`, `sin`, `cos`, `tanh` | nothing: the member's own |
| `Comparable` | members `String`, `SubString{String}`, `Char`, `Symbol`, `Bool` | they have both operations and keep both laws |

**Out, and by which clause:**
- `0.5 * x` (**3**): a `Float32` times a `Float64` is a `Float64`. `oftype(x, 0.5) * x` stays. `x < 0.5` (**1**): Base compares exactly, and `x < oftype(x, 0.5)` rounds first.
- `x / n` for integers (**3**): `Int / Int` is a `Float64`, `BigInt / Int` a `BigFloat`.
- `floor`, `round`, `trunc`, `floor(Int, x)`, `isinteger`, `div`, `rem`, `mod` (**5**): each an algorithm of its own, and in use (8 to 39 methods). They would be two more traits below. Not built.
- `Float64(x)`, `Int(x)` of a float (**1**): a dual number refuses the first on purpose.
- `oneunit`, `real`, `conj`: `one(x)` and `x` say the same for a member. `iszero` at `Arithmetic` (**3**): a symbolic number's `==` is no `Bool`.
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

