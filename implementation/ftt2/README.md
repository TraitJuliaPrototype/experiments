# FT-T2: the numeric tier (W-192 item (2b))

Stage FT-T2 of W-192, item (2b): the surface's numeric tier (traits §10.1, §10.6), T-199 first. By one Opus agent, no
further agent. **Status:** built, not merged; an Opus review follows before the merge.

| Repository | Branch | Head | Base | Worktree |
|---|---|---|---|---|
| julia | `ftt2` | 912a0f4c10 | `next` 383cadce0e | `wt/ftt2-julia` |
| TraitWorld | `ftt2` | 7bad0b9 | `unified` 4fc42fa | `wt/ftt2-tw` |
| TraitDifferentialEquations | `ftt2` | def9f76 | `unified` 21a5aa5 | `wt/ftt2-tde` (its manifest names `wt/ftt2-tw`, not committed) |
| experiments | `ftt2` | | `main` 44331da | `wt/ftt2-root/experiments` (a root of its own for `run_all.sh`) |
| writeup | `ftt2-writeup` | | `main` 9022fc0 | `wt/ftt2-writeup` |

Julia's commits: 264155319c (T-199 in the compiler, the runtime's `Self` mark, the hierarchy), f1fb334b84 and d7a3a49c48
(`Ordered` in `Base.Order`), bf9bac86d3 and 912a0f4c10 (the equality family at a kept form of `Equatable` or `Ordered`).
Rows 307 to 310 of [Julia's changes](../../../writeup/design/julia-changes.md) on the writeup branch.

## 1. What each item became

### 1. T-199 at the rule (traits §10.1, §14.1; the design note, rule 22)

The pattern (the review of FT-T1, H4): a **universal** variable bounded by a trait was read at the trait's box, an
**existential**. Two values of the variable were then two values known only by the trait, of types that may differ, so no
same-type operation applied. It was wider than `HasLength`'s `L`: a `where T <: IntegerLike` variable with `a + b` and a
declared `::T` was refused too (probe P0, `logs/p0-p0b.log`: rule 16 at the conversion of the sum to the box).

The fix, at the rule:
- **The check** (`check_signature`, `_close_trait!`, TraitWorld `src/standin.jl`): a variable bounded by a trait with a
  same-type operation (an operation whose result is `Self` beside a `Self` receiver, or that types two arguments `Self`, in
  the trait or a supertrait) is checked at **one opaque stand-in declared under its bound**, `mutable struct
  Opaque_k_under_X <: X` with no binding (kind `:member`, `_bounded_standin!`). This covers a `where` variable and a trait's
  parameter in a check signature (`L` of `HasLength`). A variable bounded by a trait with no such operation (`Equatable`,
  `ConvertsTo{T}`) keeps its box; an existential at a place keeps its box (`_place_seeds`: two reads of a place are two
  values).
- **Subtyping needs no membership:** `struct S <: X` with a set `X` gives `S <: X` by the chain (compiler §4.2), and the
  supertraits are set-in-set entries consulted on `S`'s chain, so `S <: Equatable` holds for a stand-in under `IntegerLike`.
  The world is not changed.
- **The compiler reads the stand-in as a member** (julia 264155319c, compiler §7.1): `declared_operation_result` takes the
  entries of the set a stand-in is declared under (`standin_set`). An operation's entry may mark the positions it types
  `Self` (a fifth element: bit 0 the result, bit i the i-th argument). At a stand-in an entry applies only where every
  marked argument is that one stand-in, and a `Self` result is the stand-in (`operation_entry_result`). So `L + one(L)` is
  an `L`; `a + b` with `b` known only by the set, or of a second variable, is no call of the same-type entry and is refused.
  At a set's value the mark is not read (`Self` is the set, as before).
- **The member hook is not asked for a stand-in** (`chain_has_memberships`, julia `src/gf.c`): it is a member by the check's
  assumption, its input; no answer is kept.
- **The boundary pass** (TraitWorld `src/package.jl`): a stand-in under a set is a value known by its set (rule 13 holds at
  a function outside the contract); an operation is a function with an entry in a set an argument is known by
  (`_set_entries_at`): Base's sets' functions (`+`, `isless`, `Int`) carry no binding flag, which was half of why U12 was
  refused; rule 16 at a stand-in reads the entries with their `Self` positions. A declared function's call that is an
  operation of the stand-in's set needs no method at the stand-in (`_standin_operation`: `isless` at `T <: Ordered`).
- `@trait`'s entries carry the mark too (`_operation_entry`, `_set_operations!`), so a library's trait with a `Self`
  result is read the same way.

Rows U10, U11, U12 pass (their `deviation` taken out); new rows N1 (pass: `a + b::T` at `T <: IntegerLike`), N2 (refuse: the
variable plus a value known only by the set), N3 (refuse: two variables). **T-199 retired** (the ledger's row on the writeup
branch).

### 2. The numeric hierarchy (traits §10.6), Base's

Declared in Base's image by one helper, `_base_trait!` (`base/declared.jl`), which makes what `@trait` makes (lowering §2):
the supertraits' memberships, the entries with their `Self` marks, the contract as data, the kept forms' memberships and
forwarders.

| Trait | Its own operations | Supertraits | Base's members |
|---|---|---|---|
| `Additive` | `+(a, b::Self)::Self`, `-(a, b::Self)::Self`, `zero(a)::Self` | | by `Arithmetic` |
| `Arithmetic` | `*(a, b::Self)::Self`, `one(a)::Self`, `oftype(a, n::Int)::Self` | `Additive` | by `IntegerLike`, `FloatLike`; `Rational{T}`, `Complex{T}` of the integers and floats below |
| `Base.Order.Ordered` | `isless(a, b::Self)::Bool`, `isequal(a, b::Self)::Bool` | | by `IntegerLike`, `FloatLike`; `Rational{T}` |
| `Bounded` | `typemin(a)::Self`, `typemax(a)::Self` | | the fixed-width integers |
| `IntegerLike` | `+`, `-`, `*` with `b::Int`, each `::IntegerLike`; `<=(a, b::Self)::Bool`; `Int(a)::Int` | `Arithmetic`, `Equatable`, `Ordered` | `Int8` … `Int128`, `UInt8` … `UInt128`, `BigInt` |
| `FloatLike` | `/(a, b::Self)::Self`, `isnan(a)::Bool`, `eps(a)::Self`, `typemax(a)::Self` | `Arithmetic`, `Equatable`, `Ordered` | `Float16`, `Float32`, `Float64`, `BigFloat` |

- BaseTraits and `TraitBase` export the six; `TraitBase` takes the operations `/`, `isnan`, `eps`, `typemin`, `typemax`.
- **The equality family at a kept form** (traits §10.6, "one unit"): `isequal`, `isless`, `hash` have one forwarder per
  form at a kept form of `Equatable` or `Ordered`. `==` has one per set: a `Bool` asserted at `Equatable`'s, unasserted (a
  `BoolLike`) at `Ordered`'s, and a joint method at `All{Equatable, Ordered}` where the two meet (`IntegerLike`, `FloatLike`
  refine both). A box of an `Ordered` member orders, compares and hashes as its value (gate n100). `Arithmetic`'s box
  forwards no comparison: it leaves equality out.
- Base's methods of `==` at abstract types now meet `==`'s `Bool` declaration through the sets that are members of
  `Equatable`; the ten n86 lists them with the reason (§2, choice 7).

### 3. Laws and their tests (traits §10.6, "Laws")

`check_laws(X, samples)` (TraitWorld `src/laws.jl`) takes the numeric hierarchy's laws, over the samples of one type (the
contract is same-type), one sample, pairs and triples:
- `Additive`: same-type results; `zero(a)` the identity (`a + zero(a) == a`, under `isequal` or `==`); `+` commutative; for
  exact members (the integers, modulo 2^n where `+` wraps; `Rational`; `Complex` of exact members) associative and `(a + b)
  - b == a`.
- `Arithmetic`: `one(a)` the identity; `oftype(a, 0) == zero(a)`, `oftype(a, 1) == one(a)`; `*` commutative; for exact
  members associative and distributive.
- `Ordered`: exactly one of `isless(a, b)`, `isless(b, a)`, `isequal(a, b)`; `isless` transitive.
- `Bounded`: `typemin(a) <= a <= typemax(a)` (by `isless`).
- `FloatLike`: `isnan(a) == !(a == a)`; `eps(a) > zero(a)` where `a` is finite (finite by the contract's operations); no
  value above `typemax(a)` but `NaN`; `a / one(a) == a`.
- `IntegerLike`: `Int(oftype(a, n)) == n` where it returns; `a + 1 == a + one(a)` where it does not wrap; `a <= b ==
  !isless(b, a)`; **`+` wraps at the width or raises** (`typemax(a) + one(a)` is `typemin(a)` or a raise); **the laws over ℤ
  for members that do not wrap** (no bound, or a raise at it): `isless(a, a + one(a))`, and an order kept by `+`.
- A raise is lawful (an overflow of `Rational{Int8}`); the identities are laws where a value equals itself (an IEEE `NaN`
  does not: a complex number with a `NaN` part multiplies to `NaN` parts); a member whose `==` is no `Bool` (a symbolic
  number) is tested for its results' types only.

**Gate `n104_numeric_tier`** runs them over Base's members (16 integers including the bounds, 15 floats including `±Inf`,
`NaN`, `-0.0`, a subnormal, `BigFloat`; rationals including `Rational{Int8}` that overflow; complex numbers of integers and
floats), and **its control finds a member that breaks each law**: a `+` that does not commute, a wrong `zero`, a wrong
`one`, an `oftype` that shifts, an order that is not total, one that is not transitive, a value above `typemax`, a
saturating `+` (neither wraps nor raises), a wrong `isnan`. It also checks the memberships and non-memberships (`Bool`,
`Complex{Bool}`, `Rational{Bool}`, `Signed`, `Number`, `Real`), a symbolic `Num`, and a box of each trait.

### 4. What a symbolic number gets

A Symbolics-like `Num <: Real`, `==` returning an expression, joined by its owner's `@implement Base.Arithmetic Num`:
- row N6 (pass): `poly(x::T)::T where {T <: Arithmetic} = x * x + one(x) - zero(x)` in `@enforce_fully_typed`, `surface =
  TraitBase`; the program calls it at `Num` and at `Int`, fully typed;
- row N7 (refuse): the same module with `if x == zero(x)` at `T <: Arithmetic`: "a branch needs a `Bool`" (`==` at a
  stand-in under `Arithmetic`, which is no `Equatable`, is `==(a, b)::BoolLike`);
- row N8 (refuse): the owner's `@implement Base.Equatable Num`: `ImplementError` (`==` at two members returns a `Num`).

### 5. The ODE port (`ODECore`)

E-590 (`forms.sh f1`, `odereport.sh r1`): the heads (julia `next` 383cadce0e, TraitWorld `unified` 4fc42fa, the port
21a5aa5), the stage with the port unchanged (`ftt2`), the stage with the port following the design (`ftt2p`, the port
def9f76).

| | heads | stage, port unchanged | stage, port following the design |
|---|---|---|---|
| uses outside the surface (`ODECore`) | 203 | 183 | 183 |
| … the names `/`, `isnan`, `eps` | 17, 2, 1 | 0 | 0 |
| uses outside the surface (`TableCore`) | 39 | 37 | |
| entries not fully typed (`ODECore`, of 128) | 55 | 55 | **54** |
| faults by kind: boundary, dispatch, rule 16, needs a method, no method, refusal, throws | 419, 24, 11, 2, 145, 98, 37 | the same | 419, 24, 11, 2, **143**, **97**, 37 |

- **No verdict changed** between the heads and the stage with the port unchanged: the same 55 entries, the same faults by
  kind (`fault_kinds.sh`: no difference). `ODECore` bounds nothing by the new traits, so the check reads it as before.
- **The port following the design:** `VectorContinuousCallback(c, a, len::Integer)` becomes `len::IntegerLike` with `n =
  Int(len)` (the contract's operation) and the comparison at `Int`. Its fault was `Int(len)` at a fresh subtype of
  `Integer`, an open abstract type whose `Int` a type under it may not have. It is now fully typed. `Bool` (an `Integer`, no
  `IntegerLike`) is refused there, as the design intends. The port's suite passes (§7).
- **What still blocks** the port's numeric code, each a proposal (§6):
  1. **Mixed arithmetic with a `Float64`.** The state's element type `T` is `Float64`, `Float32` or a dual number; time and
     step are `Float64`; every kernel mixes them (`dt * a21 * k1[j]`; the report: `*(::T, ::Float64)` 5 times,
     `-(::Int, ::T)`). The tier's contracts are same-type and convert only from an `Int` (`oftype(a, n::Int)`), so bounding
     `T` by `FloatLike` types none of `tsit5_step!`, `tsit5_interp!`, `initdt`, `fd_jacobian!`.
  2. **Operations at the type:** `zero(::Type{T})` 4 times, `zeros(T, n)` 4 times. The contracts have value forms only.
  3. **Comparisons and the elementary functions:** `>` 9, `<` 7, `max` 6, `min` 6, `!=` 5, `sqrt` 5, `abs` 4, `>=` 3, `^` 3,
     `abs2` 2, `clamp` 1 uses outside the surface; `FloatLike` has `isless` (the total order) and no IEEE comparison, no
     `abs`, `sqrt`, `max`, `min`.
  4. **A time "of any real type, converted":** `step!(i, dt::Real)` (`T(dt)`, `dt > 0`), `parameters_at(s, τ::Real)` and
     `(s::ODESolution)(τ::Real)` (`Float64(τ)`) take an `Int` time too. `ConvertsTo{Float64}` excludes `Int` (the conversion
     rounds), so no bound of the tier states "converts to `Float64`, rounding".
  5. **Dual numbers:** bounding `T` by `FloatLike` refuses a dual state unless ForwardDiff (the type's owner) joins
     `FloatLike`; the port promises gradients through the solve.

### 6. and 7.: §3 (the cost), §4 (what broke), §5 (proposals), §7 (the runs).

## 2. The choices, each mine, each for the review

1. **The stand-in is for a variable bounded by a trait with a same-type operation,** a `where` variable as well as a trait's
   parameter (the review's recommendation, §3.2: "a variable or associated parameter"). T-199's text names only the
   associated parameter; the `where` variable is the same pattern (P0B). Traits §14.1 says "the box `Dynamic{X}` at an
   argument at a trait" and §10.4 "a variable bounded by `Equatable` is checked at its box": both hold (an argument at a
   trait is an existential, `Equatable` has no same-type operation). Proposal 1 for §14.1's text.
2. **The `Self` mark is a fifth element of the compiler's entry,** not a new type in Core: an `Int` bitmask, read only at a
   stand-in. Four-element entries stay valid.
3. **`Ordered` is `Base.Order.Ordered`:** Base's own `Ordered` is a value of `OrderStyle` (`base/traits.jl`), which Base's
   `set.jl` uses; changing it would touch plain code. BaseTraits and `TraitBase` export it as `Ordered`; it prints as
   `Ordered` where that name is visible. The contract data names it `Order.Ordered`.
4. **`IntegerLike`'s members are concrete** (the fixed-width integers and `BigInt`), not `Signed` and `Unsigned`: it refines
   `Equatable`, whose members are never an open abstract type (traits §10.4: a `Signed` type of a package may return
   anything from `==`). Traits §10.1's table names `Signed`, `Unsigned`: proposal 2.
5. **`Rational` and `Complex`:** `Rational{T}` of the fixed-width integers and `BigInt` is `Arithmetic` and `Ordered` (exact;
   an overflow raises, `OverflowError`), no `FloatLike` (no `eps`); `Complex{T}` of the integers and the floats is
   `Arithmetic`, no `Ordered`. `Rational{Bool}`, `Complex{Bool}` are none (`true + true` is an `Int`). The IEEE floats are no
   `Bounded` (`typemax` is `Inf`, and `NaN` sorts after it: the law fails); `FloatLike` has `typemax` as its infinity.
6. **`IntegerLike`'s `+`, `-`, `*` at `Self` are `Additive`'s and `Arithmetic`'s,** inherited, not redeclared; at a set's value
   the result is the set, as before (`Self` is the set there). Its `isless` is `Ordered`'s.
7. **Gate n86's list takes 10 entries:** `==` at `AbstractArray` and LinearAlgebra's `Factorization` (they meet the `Bool`
   declaration through the sets that are members of `Equatable`; a type under them that joined such a set is refused at its
   membership's check), and `Ordered`'s 8 `==` forwarders (where they meet the `Bool` declaration the joint method is more
   specific and asserts it). The gate's reading does not see that dispatch shadows them.
8. **A membership's check takes a result of the member's own type where the declared result holds the instance being
   declared** (`_check_contract!`, `src/check.jl`): `IntegerLike`'s `a + n::Int` declared `::IntegerLike` and served by a
   package's type returning itself was refused at that type's own membership, which is not yet in force while it is checked.
   The check holds under the membership it checks. Found by n104's control type; no Base member meets it (their mixed
   arithmetic returns an `Int`).
9. **`Hashable` is not built:** `IntegerLike` and `FloatLike` refine `Equatable` and `Ordered`, not `Hashable` (§10.6), so this
   tier needs none of it; the containers tier builds it.
10. **The ODE port moves one method** (§1.5). Bounding the state's type by `FloatLike` would refuse dual numbers and type no
    kernel (mixed arithmetic): not the port following the design but a regression of its API; recorded as blocks.

## 3. The cost (E-591) and the load (E-592)

`measure.sh m1`, `load.sh l1`: the heads (julia `next` 383cadce0e, TraitWorld `unified` 4fc42fa, the port 21a5aa5), the
stage with the port unchanged (`ftt2`: julia `ftt2` 912a0f4c10, TraitWorld `ftt2` 7bad0b9) and with the port following the
design (`ftt2p`, the port def9f76); one job on csp14c01, load 96 to 101 of 128 (others' jobs), 4 cores, 4 threads. Cold:
`gt39.jl`, two precompiles without and two with the check, alternating. Warm: `timed.jl`, the check three times in one
session; run 1 is a first run in its process. The load: 4 fresh processes for the library, 2 for `ODECore`, images written.

| | `TableCore` heads | stage | `ODECore` heads | stage | stage, the port following the design |
|---|---|---|---|---|---|
| precompile without the check | 3.0, 3.0 s | 3.0, 3.0 s | 6.0, 6.3 s | 6.4, 6.4 s | 6.2, 6.5 s |
| precompile with the check | 10.4, 10.3 s | **10.9, 10.8 s** | 60.8, 60.3 s | **61.8, 62.3 s** | 61.7, 62.0 s |
| the check warm, run 1 | 12.27 s | 12.68 s | 80.96 s | 82.68 s | 82.11 s |
| the check warm, runs 2 and 3 | 2.24, 2.22 s | **2.39, 2.36 s** | 45.5, 47.3 s | **46.8, 48.9 s** | 46.7, 48.5 s |
| allocated, warm run 2 | 0.92 GiB | 0.92 GiB | 8.64 GiB | 8.72 GiB | |

| Load | heads | stage |
|---|---|---|
| `using TraitWorld` | 0.199 to 0.205 s | **0.189 to 0.193 s** |
| `using ODECore` | 0.585, 0.601 s | **0.466, 0.470 s** |

- **The check is 2 to 6 % longer** on the stage: `TableCore` 0.5 s cold (the spread 0.1 s) and 0.15 s warm; `ODECore` 1.5 s
  cold (E-584's spread about 1 s) and 1.4 s warm, 1 % more allocated. Over the registered spread for `TableCore`, at it for
  `ODECore`. **Not profiled** (the rule: profile before attributing). The places the stage adds work at every call the check
  meets are the boundary hook's `_set_entries_at` (the operation entries of a set an argument is known by, at each call at
  an open value) and `_same_type_trait` at each trait-bounded variable; both read fixed data and could be memoized per
  (function, set). Recorded at GT-39 for the main session (proposal 5 below).
- **The image and the precompile without the check are unchanged.** Base's numeric traits are in Base's image: the
  library adds no membership of Base's numbers.
- **The loads are shorter on the stage,** the library's by 0.01 s and `ODECore`'s by 0.12 s. **Not profiled**, so not
  attributed; a candidate is `IntegerLike`'s members, concrete types now where they were `Signed` and `Unsigned`
  (patterns a walk replays against).

## 4. What broke, and how it was fixed

| What | Pattern | Fix | Where |
|---|---|---|---|
| Base's image: `MethodError(Base.Ordered, ())` in Docs (b1) | Base's `Ordered` is `OrderStyle`'s value | the set in `Base.Order` (choice 3) | f1fb334b84 |
| `@eval Order public Ordered` parsed as three arguments (b2) | | `Core.eval(Order, Expr(:public, :Ordered))` | d7a3a49c48 |
| P1H: `isless` at `T <: Ordered` refused, "needs a method" | a declared function that is also an operation: the walk asked for a method covering the stand-in | `_standin_operation` | TraitWorld c10f727 |
| gate n100: `KeyError: IntegerLike`; an `Ordered` box forwarded `isequal` and not `==` or `hash` | the family is one unit at a kept form (§10.6): `isequal` without `hash` breaks `Dict` | the family at a kept form of `Equatable` or `Ordered`; n100 takes samples of the new sets and `isless` | bf9bac86d3, 912a0f4c10; gate n100 |
| gate n86: `==`'s forwarders read `Any` at the `Bool` declaration | one method for two sets cannot show the `Bool` at their intersection | per set, with a joint method at `All{Equatable, Ordered}` (912a0f4c10); the list (choice 7) | |
| `operations.jl`: a float's traits | the test pinned the list | the test follows the design | TraitWorld b913959 |
| n104: `a + 1 == a + one(a)` at `typemax(Int8)`; `Rational{Int8}` overflow raised out of the laws; a complex `NaN` broke `a * one(a)`; `isinf` outside `FloatLike`'s contract | laws stated too strongly, or with a function outside the contract | where it does not wrap; a raise is lawful; identities where `a == a`; finiteness by the contract | TraitWorld 47a388a, 774e5d5, 7bad0b9 |
| n104: a package's `IntegerLike` refused at its own check | choice 8 | `_check_contract!` | TraitWorld f9a4c95 |

## 5. Proposals (rules beyond what the references say; not decided)

1. **Traits §14.1:** "A variable bounded by a trait with a same-type operation (`Self` as a result beside a `Self` receiver,
   or at two arguments, in the trait or a supertrait), a `where` variable or a trait's parameter, is checked at one opaque
   stand-in declared under its bound, which the compiler reads as a member (compiler §7.1); any other trait-bounded variable
   at its box; an existential at a place at its box." Compiler §7.1: the stand-in under a set and the entries' `Self` mark
   (its §4.1 entry layout gains the fifth element).
2. **Traits §10.1's table:** `IntegerLike <: All{Arithmetic, Equatable, Ordered}`, its own operations as built (§1.2), its
   members the fixed-width integers and `BigInt`; §10.4: Base declares the numeric hierarchy, `Ordered` (in `Base.Order`)
   and `Bounded` with their forwarders; §10.6: the members (choice 5), the laws as tested (§1.3: the identities where a value
   equals itself, a raise lawful, the ℤ laws for members that do not wrap, wrap-or-raise at the width).
3. **The ODE port's blocks** (§1.5), for the tiers' design (traits §10.6; other languages' numeric protocols, the comparison
   §14.3):
   - (a) a conversion from a `Float64` in `FloatLike`'s contract (`oftype(a, x::Float64)::Self`, Swift's
     `BinaryFloatingPoint.init(_:)`), so mixed arithmetic is written `oftype(k, dt) * k`; for a dual number it is a constant;
   - (b) operations at the type, `zero(::Type{Self})`, `one(::Type{Self})` (Rust's `num_traits::Zero::zero()`), with
     `fill(zero(T), n)` once containers are in the surface;
   - (c) IEEE comparison and the elementary functions as a trait of their own or in `FloatLike` (`<`, `<=`, `abs`, `sqrt`,
     `max`, `min`): §10.6 keeps `<` outside `Ordered` on purpose, so this is a `FloatLike` question;
   - (d) a bound for "converts to `Float64`, possibly rounding" for an API that takes a time of any real type.
4. **Gate n86's reading** of a method another method shadows at the meeting: a verdict could ask whether a more specific
   method of Base's covers the intersection (choice 7), so a joint method's sets need no list.
5. **GT-39:** memoize the boundary hook's `_set_entries_at` and `_same_type_trait` per (function, set), after a profile
   confirms they hold the check's 2 to 6 % (§3).

## 6. Found on the way, outside this stage

- **Julia's static check of GC roots** finds 3 findings in `gf.c` at lines 5303, 5324, 5362
  (`activation_new_by_name`'s arrays, unrooted across `jl_type_morespecific`), on the heads as on the stage
  (`logs/sagc-heads.log`, `logs/sagc-b5.log`): FT-L's C-186 commit 8bff51f9dd, merged into `next` without the check. The
  stage's own changes add none.

## 7. The runs

Compute nodes, QoS standby, 4 to 32 cores. Builds b1 (failed: `Base.Ordered`), b2 (failed: `public`), b3 d7a3a49c48, b4
bf9bac86d3, b5 912a0f4c10.

| Run | Build | What | Result | Log |
|---|---|---|---|---|
| p0 | heads | T-199's refusal; a `where T <: IntegerLike`; a type under a set | U12's rule 13; P0B rule 16; the stand-in a subtype | `logs/p0-p0b.log` |
| p1 | b3 | the hierarchy, members at first use, boxes, P1A to P1I | all as expected but P1H (fixed: c10f727) | `logs/p1-b3.log` |
| c2 | b3 | corpus, library, gates n100 to n103, n86, n81 to n85, n19, n93 to n97 | corpus 94 of 97 (X14, Y6, Z9 expected); library 26 of 26; n100, n86 failed | `logs/check-c2.log` |
| c4 | b5 | the same with n104 | corpus 94 of 97; library 26 of 26; n86 (`Ordered`'s `==`), n104 (the laws) failed | `logs/check-c4.log` |
| n104a to d | b5 | gate n104 alone | the laws' fixes; **OK** | `logs/n104_numeric_tier-n104d.log` |
| f1, r1 | b5 | E-590 | §1.5 | `logs/forms-*-f1.txt`, `logs/odereport-*-r1.txt` |
| sagc | b5 | the static check of GC roots, `datatype.c`, `gf.c`; `gf.c` on the heads | 3 findings each, FT-L's (§6) | `logs/sagc-*.log` |
| m1, l1 | b5 | E-591, E-592 | §3 | `logs/measure-m1.txt`, `logs/cold-*-m1.txt` (truncated: the report is in `odereport-*`), `logs/warm-*-m1.txt`, `logs/load-l1.txt` |
| r1 (`fullrun.sh`) | b5, TraitWorld 7bad0b9, the port def9f76 | the corpus, the library, every gate, the ODE suite, the forks' session check, the four programs trimmed | **corpus 94 of 97** (X14, Y6, Z9 the expected failures of T-193, C-184, T-195); **library 26 of 26**; **gates 139 of 140** (n72: its environment, ignored by git, absent in the stage's root; copied in with the library at `wt/ftt2-tw`, as FT-S3 and FT-T1 did: n72b passes), **stage gates 9 of 9**; the forks pass; **the four programs 0 errors each, outputs equal, PNGs equal** (5.3, 7.9, 7.5, 7.2 MB); the ODE suite stopped at Pkg's source path (the worktree's `Project.toml` named `../TraitWorld`: set to `../ftt2-tw`, not committed, as FT-L's) | `logs/check-r1.log`, `logs/gates-r1.log`, `logs/suites-r1.log`, `logs/m-builds-r1.log` |
| n72b, r2 | the same | gate n72; the ODE port's suite | **pass; pass** | `logs/gates-n72b.log`, `logs/suites-r2.log`, `logs/tde-r2.log` |

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`. The scripts resolve the
root as `wt/ftt2-root`; each setting has a depot of its own (`wt/ftt2-depot-<setting>`).

| Script | What |
|---|---|
| `build.sh <label> [tree]` | build `wt/ftt2-julia` |
| `probe.sh <file.jl> <label>` | a probe on the stage's trees (`probes/p0.jl`, `p1.jl`, a gate alone) |
| `check.sh <label> [corpus] [lib] [gate patterns…]` | the corpus (`-v`), the library's 26 files, the given gates (`'n104_*'`) |
| `gates.sh <label> [pattern…]` | every gate (no pattern) with the stage's gates |
| `suites.sh <label> [tde forks mbuilds]`, `m-builds.sh` | the ODE port's suite (`wt/ftt2-tde`), the forks' session check, the four programs trimmed (`env-demo`, the port at `wt/ftt2-tde`) |
| `fullrun.sh <label>` | all of the above |
| `forms.sh <tag>`, `odereport.sh <tag> [settings]`, `fault_kinds.sh <a> <b>` | E-590 |
| `measure.sh <tag>`, `timed.jl`, `gt39.jl` | E-591 |
| `load.sh <tag>` | E-592 |
