# FT-T2: the numeric tier (W-192 item (2b))

Stage FT-T2 of W-192, item (2b): the surface's numeric tier (traits §10.1, §10.6), T-199 first. By one Opus agent, no
further agent. **Status:** built; reviewed by Opus ([the review](../../../writeup/reviews/2026-12-13-ftt2.md), H1 to H4);
the decisions the main session took from it (traits §10.6) built (§1.8); the check's cost after it attributed and fixed
(§3). **Merged** after the full runs r3 and r4 (§7): julia `next` 311b2950c3, TraitWorld `unified` 1dc4205,
TraitDifferentialEquations `unified` 21797a5.

| Repository | Branch | Head | Base | Worktree |
|---|---|---|---|---|
| julia | `ftt2` | decdc142f0 | `next` 383cadce0e | `wt/ftt2-julia` |
| TraitWorld | `ftt2` | 9396f54 | `unified` 4fc42fa | `wt/ftt2-tw` |
| TraitDifferentialEquations | `ftt2` | e2d8d44 | `unified` 21a5aa5 | `wt/ftt2-tde` (its manifest names `wt/ftt2-tw`, not committed) |
| experiments | `ftt2` | | `main` 44331da, with `ftt2-review` c3e5493 | `wt/ftt2-root/experiments` (a root of its own for `run_all.sh`) |
| writeup | `ftt2-writeup` | | `main` 3d64d6f | `wt/ftt2-writeup` |

Julia's commits: 264155319c (T-199 in the compiler, the runtime's `Self` mark, the hierarchy), f1fb334b84 and d7a3a49c48
(the order trait in `Base.Order`, before the review), bf9bac86d3 and 912a0f4c10 (the equality family at a kept form);
after the review 13b7f0795a (H1, H3, `Comparable` in Base, `FloatLike`'s IEEE operations, `zero(T)`), 772b2b3a1c and
8611ed7ca8 (`FloatLike`'s defaults), 92bfd68f5d (an intersection's stand-in left to T-200), decdc142f0 (the verifier's
message); bdc470a9a0 the GC roots of FT-L's commit (§6). Rows 307 to 312 of
[Julia's changes](../../../writeup/design/julia-changes.md).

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
  **At a set's value the mark is read too** (H3, §1.8): two marked arguments known only by the set may be two members, so
  `x::IntegerLike + y::IntegerLike` is no call of the entry (row N12); one marked argument, or a type value at the set's own
  type, keeps the set as the result.
- **A kept form is never bound to a same-type variable** (H1, §1.8): the kept forms `Dynamic{X}`, `Compiled{X}` are members
  of `X`, and two boxes may hold two members, so under closed rules (a program's check, a trimmed build) a method match that
  binds a variable bounded by a trait with a same-type operation at a kept form is dropped (`closed_drop_kept_bindings`,
  `binds_kept_same_type` in the compiler; the verifier names the rule). Rows N9, N10, N11.
- **The member hook is not asked for a stand-in** (`chain_has_memberships`, julia `src/gf.c`): it is a member by the check's
  assumption, its input; no answer is kept.
- **The boundary pass** (TraitWorld `src/package.jl`): a stand-in under a set is a value known by its set (rule 13 holds at
  a function outside the contract); an operation is a function with an entry in a set an argument is known by
  (`_set_entries_at`): Base's sets' functions (`+`, `isless`, `Int`) carry no binding flag, which was half of why U12 was
  refused; rule 16 at a stand-in reads the entries with their `Self` positions. A declared function's call that is an
  operation of the stand-in's set needs no method at the stand-in (`_standin_operation`: `isless` at `T <: Comparable`).
- `@trait`'s entries carry the mark too (`_operation_entry`, `_set_operations!`), so a library's trait with a `Self`
  result is read the same way.

Rows U10, U11, U12 pass (their `deviation` taken out); new rows N1 (pass: `a + b::T` at `T <: IntegerLike`), N2 (refuse: the
variable plus a value known only by the set), N3 (refuse: two variables). **T-199 retired** (the ledger's row). A variable
bounded by an intersection (`T <: All{IntegerLike, Bounded}`) keeps its box: a stand-in declared under `All{X, Y}` is no
subtype of `X` (T-200, rows N13, N14 expected failures; §1.8).

### 2. The numeric hierarchy (traits §10.6), Base's

Declared in Base's image by one helper, `_base_trait!` (`base/declared.jl`), which makes what `@trait` makes (lowering §2):
the supertraits' memberships, the entries with their `Self` marks, the contract as data, the kept forms' memberships and
forwarders.

| Trait | Its own operations | Supertraits | Base's members |
|---|---|---|---|
| `Additive` | `+(a, b::Self)::Self`, `-(a, b::Self)::Self`, `zero(a)::Self`, `zero(t::Type{Self})::Self` | | by `Arithmetic` |
| `Arithmetic` | `*(a, b::Self)::Self`, `one(a)::Self`, `oftype(a, n::Int)::Self` | `Additive` | by `IntegerLike`, `FloatLike`; `Rational{T}` of the integers; `Complex{T}` of the integers, the floats and those rationals |
| `Comparable` | `isless(a, b::Self)::Bool`, `isequal(a, b::Self)::Bool` | | by `IntegerLike`, `FloatLike`; `Rational{T}` |
| `Bounded` | `typemin(a)::Self`, `typemax(a)::Self` | | the fixed-width integers |
| `IntegerLike` | `+`, `-`, `*` with `b::Int`, each `::IntegerLike`; `<=(a, b::Self)::Bool`; `Int(a)::Int` | `Arithmetic`, `Equatable`, `Comparable` | `Int8` … `Int128`, `UInt8` … `UInt128`, `BigInt` |
| `FloatLike` | `/(a, b::Self)::Self`, `isnan(a)::Bool`, `eps(a)::Self`, `typemax(a)::Self`; IEEE `<(a, b::Self)::Bool`, `<=(a, b::Self)::Bool`; `abs(a)::Self`, `sqrt(a)::Self`; `oftype(a, x::Float64)::Self`; with defaults `max(a, b::Self)::Self`, `min(a, b::Self)::Self`, `clamp(a, lo::Self, hi::Self)::Self`, `abs2(a)::Self`, `^(a, n::Int)::Self` | `Arithmetic`, `Equatable`, `Comparable` | `Float16`, `Float32`, `Float64`, `BigFloat` |

- BaseTraits and `TraitBase` export the six; `TraitBase` takes the operations `/`, `isnan`, `eps`, `typemin`, `typemax`,
  `<`, `abs`, `sqrt`, `max`, `min`, `clamp`, `abs2`, `^` (83 names).
- **`FloatLike`'s defaults** are methods at the set (`base/declared.jl`): `max`, `min` (a `NaN` where either argument is one,
  as Base's), `abs2` (`a * a`), `^` (by squaring, from `*`, `one`, `/`). A member's own method of Base's at a closed type
  outranks them (compiler §5.2); each is typed so that no method of Base's at a member is less specific in any argument
  (`^`'s power an `Integer`, as Base's `^(::Float64, ::Integer)`), or the two are ambiguous there (b7, §4). `clamp`'s
  default is Base's own generic method, since a method at the set would outrank Base's for its floats. P2: no ambiguity
  among Base's numeric functions (`logs/p2-b8.log`).
- **`zero(T)`** is `Additive`'s, an operation at the type (`Type{Self}` its receiver, marked as a `Self` position):
  `zero(T)` at a stand-in is the stand-in.
- **The equality family at a kept form** (traits §10.6, "one unit"): `isequal`, `isless`, `hash` have one forwarder per
  form at a kept form of `Equatable` or `Comparable`. `==` has one per set: a `Bool` asserted at `Equatable`'s, unasserted
  (a `BoolLike`) at `Comparable`'s, and a joint method at `All{Equatable, Comparable}` where the two meet (`IntegerLike`,
  `FloatLike` refine both). A box of a `Comparable` member orders, compares and hashes as its value (gate n100).
  `Arithmetic`'s box forwards no comparison: it leaves equality out.
- Base's methods of `==` at abstract types meet `==`'s `Bool` declaration through the sets that are members of
  `Equatable`; the ten n86 lists them with the reason (§2, choice 7).

### 3. Laws and their tests (traits §10.6, "Laws")

`check_laws(X, samples)` (TraitWorld `src/laws.jl`) takes the numeric hierarchy's laws, over the samples of one type (the
contract is same-type), one sample, pairs and triples:
- `Additive`: same-type results; `zero(T) == zero(a)` at the member's type; `zero(a)` the identity (`a + zero(a) == a`, under `isequal` or `==`); `+` commutative; for
  exact members (the integers, modulo 2^n where `+` wraps; `Rational`; `Complex` of exact members) associative and `(a + b)
  - b == a`.
- `Arithmetic`: `one(a)` the identity; `oftype(a, 0) == zero(a)`, `oftype(a, 1) == one(a)`; `*` commutative; for exact
  members associative and distributive.
- `Comparable`: exactly one of `isless(a, b)`, `isless(b, a)`, `isequal(a, b)`; `isless` transitive.
- `Bounded`: `typemin(a) <= a <= typemax(a)` (by `isless`).
- `FloatLike`: `isnan(a) == !(a == a)`; `eps(a) > zero(a)` where `a` is finite (finite by the contract's operations); no
  value above `typemax(a)` but `NaN`; `a / one(a) == a`; `oftype(a, 1.0) == one(a)`; `abs(a)` not below `zero(a)` where
  `a` is no `NaN`; IEEE `a < b` is `isless(a, b) && !(a == b)` where neither is a `NaN` (`-0.0 < 0.0` is false), `a <= b`
  is `a < b || a == b`; `a / b` of `a`'s type.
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
`Complex{Bool}`, `Rational{Bool}`, `Signed`, `Number`, `Real`), a symbolic `Num`, and a box of each trait. It also runs
`Complex{Rational{Int}}` (choice 5) and the IEEE laws over the floats.

### 4. What a symbolic number gets

A Symbolics-like `Num <: Real`, `==` returning an expression, joined by its owner's `@implement Base.Arithmetic Num`:
- row N6 (pass): `poly(x::T)::T where {T <: Arithmetic} = x * x + one(x) - zero(x)` in `@enforce_fully_typed`, `surface =
  TraitBase`; the program calls it at `Num` and at `Int`, fully typed;
- row N7 (refuse): the same module with `if x == zero(x)` at `T <: Arithmetic`: "a branch needs a `Bool`" (`==` at a
  stand-in under `Arithmetic`, which is no `Equatable`, is `==(a, b)::BoolLike`);
- row N8 (refuse): the owner's `@implement Base.Equatable Num`: `ImplementError` (`==` at two members returns a `Num`).

### 5. The ODE port (`ODECore`)

E-590: the heads (julia `next` 383cadce0e, TraitWorld `unified` 4fc42fa, the port 21a5aa5); the stage before the review
(julia 912a0f4c10, TraitWorld 7bad0b9: `forms.sh f1`, `odereport.sh r1`) with the port unchanged (`ftt2`) and following the
design (`ftt2p`, the port def9f76); the stage after the review (julia decdc142f0, TraitWorld 9931561, the port e2d8d44:
`forms.sh f3`, `port-r3`).

| | heads | before the review, port unchanged | before, port following | after the review, port following |
|---|---|---|---|---|
| uses outside the surface (`ODECore`) | 203 | 183 | 183 | **149** |
| … `/`, `isnan`, `eps` | 17, 2, 1 | 0 | 0 | 0 |
| … `<`, `max`, `min`, `sqrt`, `abs`, `^`, `abs2`, `clamp` | 7, 6, 6, 5, 4, 3, 2, 1 | the same | the same | **0** |
| … `>`, `!=`, `>=`, `zeros` | 9, 5, 3, 4 | the same | the same | the same |
| uses outside the surface (`TableCore`) | 39 | 37 | | 32 |
| entries not fully typed (`ODECore`, of 128) | 55 | 55 | **54** | **54** |
| faults by kind: boundary, dispatch, rule 16, needs a method, no method, refusal, throws | 419, 24, 11, 2, 145, 98, 37 | the same | 419, 24, 11, 2, 143, 97, 37 | 420, 24, 11, 2, 142, 96, 37 |

- **No verdict changed** between the heads and the stage with the port unchanged: the same 55 entries, the same faults by
  kind (`fault_kinds.sh`: no difference). `ODECore` bounds nothing by the new traits, so the check reads it as before.
- **The port following the design**, two changes:
  1. `VectorContinuousCallback(c, a, len::Integer)` becomes `len::IntegerLike` with `n = Int(len)` (the contract's
     operation) and the comparison at `Int` (def9f76). Its fault was `Int(len)` at a fresh subtype of `Integer`, an open
     abstract type whose `Int` a type under it may not have. It is now fully typed. `Bool` (an `Integer`, no `IntegerLike`)
     is refused there, as the design intends.
  2. **Time is a `Float64` in the core's API** (decision 6; e2d8d44): the solution's call `(s::ODESolution)(τ::Float64)`,
     `parameters_at(s, τ::Float64)`, `step!(i, dt::Float64)`, a `DiffEqArray`'s call. A caller converts an `Int` time. The
     state's element type keeps its generic `T`: a dual number is no `FloatLike` member until ForwardDiff, its owner, joins
     it, and the port promises gradients through the solve.
  The port's suite passes (§7).
- **The uses `FloatLike`'s IEEE operations take in** (decision 6) are the 34 above; the count by name is in
  `logs/forms-odecore-ftt2p-f3.txt`. They are uses in kernels at the state's `T`, and stay outside the surface until `T` is
  bounded by `FloatLike`, which waits for the dual numbers' owner.
- **At the port's precompile the check counts 55** (probe P5, `logs/p5-a.log`): the walk cannot read the port's fixed
  entry, `VectorContinuousCallback(::Any, ::Any, ::IntegerLike)`, in the process that writes the image, and reads it (fully
  typed) in a session. The other 22 unread faults are the same in both. Traits T-201; not traced (a candidate: the
  inferred code a process that writes an image does not keep).
- **What still blocks** (`logs/odereport-ftt2p-r3.txt`; the 54 entries; 88 rule 7, 44 rule 5, 8 rule 8 heads):
  1. **The callbacks' dispatch** over a tuple of callbacks of several types: `_enter_callback!` unresolved in 51 refusals,
     `enter_callbacks!` in 36 faults (a run-time site per callback).
  2. **Fields typed `Any`** (rule 8): `sys` of four types, `prob`, `mass_matrix`, `jac_prototype` (twice).
  3. **The solver's caches at an open type:** `Newton`, `DenseLU`, `_mass_matrix`, `_has_identity_mass`, `_saved` (28
     faults), `core_rhs!`, `core_problem`.
  4. **Dual numbers:** `ODETag`, `zero` at the state's type (ForwardDiff's to join `FloatLike`).
  5. **Base's flips of the order** `>`, `>=`, `!=` (17 uses): Base defines them from `<`, `<=`, `==` at every type; the
     surface does not take them (proposal 6).

### 6. and 7.: §3 (the cost), §4 (what broke), §5 (proposals), §7 (the runs).

### 8. After the review: the decisions built

The Opus review ([`writeup/reviews/2026-12-13-ftt2.md`](../../../writeup/reviews/2026-12-13-ftt2.md)) found H1 to H4; the
main session took nine decisions (traits §10.6). Rows N9 to N14 and its probes came from the review's branch `ftt2-review`.

| Decision | What was built | Where | Rows, probes |
|---|---|---|---|
| H1 (blocks): a same-type variable is never bound at a kept form | under closed rules a method match binding such a variable at `Dynamic{X}` or `Compiled{X}` is dropped; the stop at a declaration declines it; the verifier: "the call binds a variable bounded by a trait with a same-type operation at a kept form (traits §10.6): two boxes may hold two members; open the boxes (`unwrap`) where the values are known"; lemma H's premise in the design note's §H | julia 13b7f0795a, decdc142f0 | N9, N10, N11 hold (the program's check refuses); P3 (`logs/p3-b9.log`) |
| H2: N11's stack overflow a verdict | **the cause:** Base's kept forms forwarded each operation at its declared signature with the trait at every further argument, so `*(a::Dynamic{Arithmetic}, b::Arithmetic)` opened `a` and called `*` again at `b`, a value known by the set whose members include the kept form itself; the split reached the forwarder again, and the passes (`adce_pass!`, `iterate_compact`) recursed. **The fix at the cause:** a kept form forwards no operation that types a second argument `Self` (two boxes are two members), none at the type, none with a default; with H3, `*(::Dynamic{Arithmetic}, ::Dynamic{Arithmetic})` has no method | julia 13b7f0795a (`_base_trait!`) | N11; P4 (`logs/p4-b9.log`: N11's body at an existential argument, two verdicts, no overflow) |
| H3: the mark at a set's value | an entry with two or more marked positions applies only where they hold one type, a stand-in or a concrete member (`operation_entry_result`); the boundary pass reads every entry with its marks (rule 16) | julia 13b7f0795a; TraitWorld 4889d37 | N12 |
| H4: an intersection's stand-in | not small: a stand-in declared under `All{X, Y}` is no subtype of `X` (subtyping through an intersection supertype is not built), so `standin_set` reads a set supertype only and an intersection bound keeps its box | julia 92bfd68f5d; TraitWorld 9098a06; traits T-200 | N13, N14 expected failures of T-200 |
| 5: the order trait is `Comparable` | declared in Base (`Base.Ordered` names `OrderStyle`'s value); BaseTraits, `TraitBase`, the laws, gates n86, n100, n104 | julia 13b7f0795a; TraitWorld 4889d37 | |
| 6: `FloatLike`'s IEEE operations | §1.2's row; the ODE port again (§1.5): time at `Float64` in its API | julia 13b7f0795a, 772b2b3a1c, 8611ed7ca8; TraitWorld 9931561; the port e2d8d44 | n104's IEEE laws |
| 7: `Complex{Rational}` an `Arithmetic` member | Base's members | julia 13b7f0795a | n104 |
| 8: proposals 1, 2 into the references | traits §10.1's table, §10.4, §10.6, §14.1; compiler §4.1's entry, §7.1; decision rows (mine) | writeup | |
| 9: the GC roots of FT-L's commit | §6 below | julia bdc470a9a0 | `logs/sagc-b9.log`: 0 findings |


## 2. The choices, each mine, each for the review

1. **The stand-in is for a variable bounded by a trait with a same-type operation,** a `where` variable as well as a trait's
   parameter (the review's recommendation, §3.2: "a variable or associated parameter"). T-199's text names only the
   associated parameter; the `where` variable is the same pattern (P0B). Traits §14.1 says "the box `Dynamic{X}` at an
   argument at a trait" and §10.4 "a variable bounded by `Equatable` is checked at its box": both hold (an argument at a
   trait is an existential, `Equatable` has no same-type operation). Proposal 1 for §14.1's text.
2. **The `Self` mark is a fifth element of the compiler's entry,** not a new type in Core: an `Int` bitmask, read only at a
   stand-in. Four-element entries stay valid.
3. **The order trait** was `Base.Order.Ordered` (Base's own `Ordered` is a value of `OrderStyle`, which `set.jl` uses).
   Decision 5 of the review names it `Comparable`, declared in Base beside the others.
4. **`IntegerLike`'s members are concrete** (the fixed-width integers and `BigInt`), not `Signed` and `Unsigned`: it refines
   `Equatable`, whose members are never an open abstract type (traits §10.4: a `Signed` type of a package may return
   anything from `==`). Traits §10.1's table names `Signed`, `Unsigned`: proposal 2.
5. **`Rational` and `Complex`:** `Rational{T}` of the fixed-width integers and `BigInt` is `Arithmetic` and `Comparable`
   (exact; an overflow raises, `OverflowError`), no `FloatLike` (no `eps`); `Complex{T}` of the integers, the floats and
   (decision 7) those rationals is `Arithmetic`, no `Comparable`. `Rational{Bool}`, `Complex{Bool}` are none (`true + true` is an `Int`). The IEEE floats are no
   `Bounded` (`typemax` is `Inf`, and `NaN` sorts after it: the law fails); `FloatLike` has `typemax` as its infinity.
6. **`IntegerLike`'s `+`, `-`, `*` at `Self` are `Additive`'s and `Arithmetic`'s,** inherited, not redeclared; at a set's value
   the result is the set where one argument is marked (H3 reads two). Its `isless` is `Comparable`'s.
7. **Gate n86's list takes 10 entries:** `==` at `AbstractArray` and LinearAlgebra's `Factorization` (they meet the `Bool`
   declaration through the sets that are members of `Equatable`; a type under them that joined such a set is refused at its
   membership's check), and `Ordered`'s 8 `==` forwarders (where they meet the `Bool` declaration the joint method is more
   specific and asserts it). The gate's reading does not see that dispatch shadows them. Accepted by the review; proposal 4
   is the principled fix.
8. **A membership's check takes a result of the member's own type where the declared result holds the instance being
   declared** (`_check_contract!`, `src/check.jl`): `IntegerLike`'s `a + n::Int` declared `::IntegerLike` and served by a
   package's type returning itself was refused at that type's own membership, which is not yet in force while it is checked.
   The check holds under the membership it checks. Found by n104's control type; no Base member meets it (their mixed
   arithmetic returns an `Int`).
9. **`Hashable` is not built:** `IntegerLike` and `FloatLike` refine `Equatable` and `Comparable`, not `Hashable` (§10.6), so this
   tier needs none of it; the containers tier builds it.
10. **The ODE port moves one method and types its time at `Float64`** (§1.5). Bounding the state's type by `FloatLike` would
    refuse dual numbers, whose owner has not joined it: not the port following the design but a regression of its API;
    recorded as a block.
11. **`FloatLike`'s `^` default takes an `Integer` power,** its contract entry an `Int`: a method `^(::FloatLike, ::Int)`
    was ambiguous with Base's `^(::Float64, ::Integer)` (more specific in the first argument, less in the second; b7). A
    default at a set is safe only where no method of Base's at a member is less specific in some argument.
12. **`FloatLike`'s `clamp` default is Base's own generic method** (`clamp(x, lo, hi)` from `<` and `>`), not a method at
    the set: a method at the set would outrank Base's untyped `clamp` for Base's own floats, changing which method plain
    code calls.

## 3. The cost (E-591) and the load (E-592)

### Before the review (`measure.sh m1`, `load.sh l1`)

The heads (julia `next` 383cadce0e, TraitWorld `unified` 4fc42fa, the port 21a5aa5), the stage with the port unchanged
(`ftt2`: julia `ftt2` 912a0f4c10, TraitWorld `ftt2` 7bad0b9) and with the port following the design (`ftt2p`, the port
def9f76); one job on csp14c01, load 96 to 101 of 128 (others' jobs), 4 cores, 4 threads. Cold: `gt39.jl`, two
precompiles without and two with the check, alternating. Warm: `timed.jl`, the check three times in one session; run 1
is a first run in its process. The load: 4 fresh processes for the library, 2 for `ODECore`, images written.

| | `TableCore` heads | stage | `ODECore` heads | stage | stage, the port following the design |
|---|---|---|---|---|---|
| precompile without the check | 3.0, 3.0 s | 3.0, 3.0 s | 6.0, 6.3 s | 6.4, 6.4 s | 6.2, 6.5 s |
| precompile with the check | 10.4, 10.3 s | 10.9, 10.8 s | 60.8, 60.3 s | 61.8, 62.3 s | 61.7, 62.0 s |
| the check warm, run 1 | 12.27 s | 12.68 s | 80.96 s | 82.68 s | 82.11 s |
| the check warm, runs 2 and 3 | 2.24, 2.22 s | 2.39, 2.36 s | 45.5, 47.3 s | 46.8, 48.9 s | 46.7, 48.5 s |
| allocated, warm run 2 | 0.92 GiB | 0.92 GiB | 8.64 GiB | 8.72 GiB | 8.71 GiB |

`using TraitWorld` 0.199 to 0.205 s against 0.189 to 0.193 s on the stage; `using ODECore` 0.585, 0.601 s against
0.466, 0.470 s.

### After the review (`measure.sh m2`, `load.sh l4`), and where the check's time went (`profside.sh s1, s2`, `proftree.sh`)

The heads as above; the stage julia `ftt2` decdc142f0, TraitWorld `ftt2` 9931561, the port e2d8d44; csp14c01, load 63
to 69 of 128, 4 cores, 4 threads.

| | `TableCore` heads | stage | `ODECore` heads | stage | stage, the port following the design |
|---|---|---|---|---|---|
| precompile without the check | 2.9, 3.0 s | 3.1, 3.0 s | 6.1, 5.9 s | 6.2, 6.3 s | 6.2, 6.1 s |
| precompile with the check | 10.1, 10.0 s | **10.6, 11.1 s** | 57.0, 57.4 s | **61.8, 61.9 s** | 61.9, 64.1 s |
| the image with the check | 1.62 MB | 1.62 MB | 5.84 MB | **6.24 MB** | 6.24 MB |
| the check warm, run 1 | 11.87 s | 12.57 s | 76.3 s | 82.09 s | 82.23 s |
| the check warm, runs 2 and 3 | 2.18, 2.14 s | **2.44, 2.33 s** | 41.88, 43.52 s | **47.52, 49.39 s** | 49.13, 50.9 s |
| allocated, warm run 2 | 0.92 GiB | 0.92 GiB | 8.64 GiB | **9.28 GiB** | 9.26 GiB |

- **The check is 8 % longer cold and 10 to 13 % warm** on the stage after the review, against 2 to 6 % before it, and
  allocates 7 % more (`ODECore`). Its own report is the same on both builds (128 entries, 6,935 walk readings, 258 apart,
  144 narrowed branches), so it reads the same code at a higher cost per step.
- **Where (the warm `ODECore` check under the profiler, the heads and the stage one after the other on one node, twice):**
  the check's snapshots 8,542 and 8,502 on the heads, 9,524 and 9,384 on the stage (10 to 12 % more). Of the difference,
  681 lie in the boundary hook, 587 and 592 of them at one line of `_outside_declarations`, rule 16's test of the
  operations' entries that H3 made read every entry with its marks (`any(e -> operation_entry_result(e, tt), ops)`); the
  next line, the declared signatures' test, holds 517 and 510, as the heads' one test held 525 and 520. The review's
  changes to the compiler (the kept-form filter, the mark's reading) hold no snapshot.
- **Below that line the time is compiling** (`proftree.sh`: `any` → `apply_generic_reach` → `jl_compile_method_internal_policy`
  → inference): the closure captures `tt`, a type value, so its type is `var"#…"{Type{Tuple{…}}}`, one per call's types,
  and `any` is compiled again for each. The heads' line paid the same for its one closure; H3 added a second.
- **The pattern, and its tool:** a closure in the check's code that captures a type value. `experiments/tools/closure_types/`
  counts, after a check, the library's closure types with a type-valued parameter and their instances: **9 closure types,
  1,977 instances** in one `ODECore` check, 1,264 of them `_boundary!`'s local `add!` capturing `tt`, 302 and 290 the two
  closures above, 76 a narrowed branch's test, 45 in five closures run once per module. **The fix at the pattern**
  (TraitWorld 9396f54): loops, and helpers that take the value as an argument. After it: **0**, and the tool's first check
  run in a fresh process takes 71.9 s against 89.5 s before. The numbers after the fix: below.
- **The image is 0.4 MB larger** with the check (`ODECore`); the same narrowed branches. Not profiled.
- **The load** (l4, `ODECore`'s image compiled without the check, then with it):

| Load | heads | stage |
|---|---|---|
| `using TraitWorld` | 0.190 to 0.207 s | 0.183 to 0.215 s |
| `using ODECore`, its image without the check | 0.526, 0.586 s | **0.461, 0.470 s** |
| `using ODECore`, its image with the check | 1.953, 1.964 s | **1.809, 1.816 s** |

- **The image with the check loads 3.5 to 4 times longer** than the one without, on both builds: what a package in a
  fully typed mode precompiles is the image with the check. Not profiled, so not attributed; recorded at GT-39.
- The loads are not longer on the stage. The shorter `ODECore` load is not profiled, so not attributed.

### After the fix (`measure.sh m3`)

The merge without the fix (`julia-next` rebuilt at `next` 311b2950c3, TraitWorld `unified` 91ad3a7: `measure.sh`'s
"heads") against the merge with it (julia `ftt2` decdc142f0, the same source, TraitWorld `ftt2` 9396f54); one job on
csp14c01, load 65 to 67 of 128, 4 cores, 4 threads. `ODECore` is the port following the design in both (the merged
`unified` 21797a5), so its walk reads 6,897 readings, 256 apart, against m2's 6,935, 258.

| | `TableCore` without the fix | with it | `ODECore` without the fix | with it |
|---|---|---|---|---|
| precompile without the check | 2.9, 2.9 s | 2.9, 2.9 s | 6.1, 6.3 s | 6.2, 6.3 s |
| precompile with the check | 10.5, 10.4 s | 10.4, 10.5 s | 61.7, 61.4 s | **54.2, 54.6 s** |
| the check, its own report | 6.71, 6.67 s | 6.6, 6.7 s | 51.95, 51.5 s | **44.55, 44.81 s** |
| the image with the check | 1.62 MB | 1.62 MB | 6.24 MB | **5.84 MB** |
| the check warm, run 1 | 12.54 s | 12.13 s | 81.98 s | **68.57 s** |
| the check warm, runs 2 and 3 | 2.33, 2.28 s | **2.03, 1.95 s** | 47.2, 48.73 s | **33.76, 33.74 s** |
| allocated, warm run 2 | 0.92 GiB | 0.91 GiB | 9.25 GiB | **8.53 GiB** |

- **The fix takes `ODECore`'s check 12 % shorter cold and 29 % warm,** its first run in a process 16 %, and 8 % less
  allocated. It takes `TableCore`'s warm check 13 % shorter; its cold precompile is the same.
- **The image is back to the heads' size** (5.84 MB): the 0.4 MB were the closures' compiled instances, which the image
  kept.
- **Against the heads before the numeric tier** (m2, the same node, another job at the same load): `ODECore` with the
  check 54.2, 54.6 s against 57.0, 57.4 s cold, 33.8 s against 41.9, 43.5 s warm; `TableCore` 2.0 s against 2.2 s warm.
  The closures the tool found were mostly older than the stage (`add!`'s 1,264 instances), so the heads paid them too.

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
| After the review, b6: `syntax: expected "end" in definition of function "($ sig)"` in Base's image | `@eval function $sig` with an interpolated call inside Base's bootstrap | `Core.eval(Base, Expr(:function, sig, body))` | 772b2b3a1c |
| b7: `MethodError(^, (10.0, -9))`, ambiguous | a default at a set less specific than Base's method at a member in one argument and more in another | `^`'s default at an `Integer` power (choice 11); `clamp`'s Base's own (choice 12) | 8611ed7ca8 |
| c5: `UndefVarError: string` in the verifier | the trimming verifier's module has no `string` | the message as one literal | decdc142f0 |
| the library's `basetraits.jl`, `operations.jl`: `only` on two `oftype` forwarders; a pinned list | the tests pinned the earlier contract | the tests follow the design | TraitWorld d363d04 |
| n104: `x ^ -1` raised at a member | a literal power lowers to `literal_pow`, which calls `inv` (outside the contract) | the law takes a variable power | gate n104 |
| H4 built, then: a stand-in under `All{X, Y}` no subtype of `X` (rows N13, N14 still refused; U-rows unchanged) | subtyping through an intersection supertype is not built (compiler §4.2 reads a set supertype on the chain) | reverted to the box; T-200 | 92bfd68f5d, TraitWorld 9098a06 |

## 5. Proposals, and what became of each

1. **Traits §14.1's stand-in** for a variable bounded by a trait with a same-type operation: **in the references**
   (decision 8 of the review; traits §14.1, compiler §7.1 with §4.1's fifth element; a decision row marked mine).
2. **Traits §10.1's table** (`IntegerLike`'s supertraits, operations and concrete members), §10.4's Base declarations,
   §10.6's members and laws: **in the references** (decision 8; a decision row marked mine).
3. **The ODE port's blocks** (§1.5), for the tiers' design:
   - (a) a conversion from a `Float64` in `FloatLike`'s contract: **decided** (decision 6: `oftype(a, x::Float64)::Self`);
   - (b) operations at the type: **decided** for `zero(T)` (`Additive`'s); `one(T)` and `zeros(T, n)` are not in it;
   - (c) IEEE comparison and the elementary functions: **decided** (decision 6: `<`, `<=`, `abs`, `sqrt` in `FloatLike`,
     defaults `max`, `min`, `clamp`, `abs2`, `^`);
   - (d) a bound for "converts to `Float64`, rounding": **not taken**; the port types its time at `Float64` (decision 6).
4. **Gate n86's reading** of a method another method shadows at the meeting: a verdict could ask whether a more specific
   method of Base's covers the intersection (choice 7), so a joint method's sets need no list. **Recorded as the principled
   fix** (decision 7 of the review accepts the list meanwhile).
5. **GT-39:** memoize the boundary hook's `_set_entries_at` and `_same_type_trait` per (function, set). **Withdrawn:** the
   review's profile of a warm `TableCore` check (its §7) puts 0 samples in either, nor in the stand-in's other functions;
   memoizing them would not recover the cost. **The side-by-side profile** (§3) attributes it: closures in the check's
   code that capture a type value, compiled again for each value. Fixed at that pattern (TraitWorld 9396f54), with a
   tool that counts the instances (`experiments/tools/closure_types/`).
6. **New: Base's flips of the order in the surface** (the review's §6, block 3: "`>`, `>=` from `<`, `<=`; `!=` from
   `Equatable`'s `==`"). They are Base's generic methods at every type (`>(x, y) = y < x`); 17 uses in `ODECore` stay
   outside the surface for want of the names alone. The surface could take them where it takes the function they flip:
   they add no method and no contract. Not decided (decision 6 lists `<`, `<=` only).

## 6. Found on the way, outside this stage: the GC roots of FT-L's commit, fixed

Julia's static check of GC roots found 3 findings in `gf.c` (`logs/sagc-heads.log`, `logs/sagc-b5.log`), on the heads as
on the stage: FT-L's C-186 commit 8bff51f9dd, merged into `next` without the check. Each is "passing a non-rooted value
as an argument to a function that may GC": a load of one of the activation's arrays, statics that `jl_memberships_activated`
(`datatype.c`) sets, roots in its own frame (`JL_GC_PUSH6`) and clears before it returns. The analyzer cannot see a root
in a caller's frame through a static:
1. `gf.c:5303`, `activation_new_more_specific`: the image's new methods by name passed to `jl_eqtable_get`; its lists and
   their methods are then held across `jl_type_morespecific`;
2. `gf.c:5324`, `activation_walked_already`: the walked (member, set instance) pairs passed to `jl_array_ptr_1d_push`,
   which may allocate;
3. `gf.c:5362`, `activation_variable_sets`: the variables' (member, set) pairs passed to `jl_array_ptr_1d_push`.
The fix (julia bdc470a9a0, a commit of its own): each load into a local promised rooted (`JL_GC_PROMISE_ROOTED`), with the
reason in a comment. No behaviour changes. `logs/sagc-b9.log`: 2 files, 0 findings.

## 7. The runs

Compute nodes, QoS standby, 4 to 32 cores. Builds b1 (failed: `Base.Ordered`), b2 (failed: `public`), b3 d7a3a49c48, b4
bf9bac86d3, b5 912a0f4c10; after the review b6 13b7f0795a (failed: `@eval function`), b7 772b2b3a1c (failed: `^`'s
ambiguity), b8 8611ed7ca8, b9 decdc142f0; `julia-next` at the merge 311b2950c3 (`logs/build-heads-merge.out`).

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
| p2 | b8 | ambiguities among Base's numeric functions; Base's members | 0 ambiguities; the members as before | `logs/p2-b8.log` |
| c5 | b8, TraitWorld 4889d37, with `ftt2-review` | corpus with N9 to N14, library, n86, n104, n100 to n103 | 97 of 103 (N9 to N11: the verifier's `string`, fixed in decdc142f0); `basetraits.jl`, `operations.jl` (the tests follow the design: d363d04); n86 (the list's names), n104 (`literal_pow`) | `logs/check-c5.log` |
| p3, p4 | b9 | H1 at a program (N9, N11's bodies); H2 at an existential argument | the kept-form refusal; two verdicts, no overflow (§1.8) | `logs/p3-b9.log`, `logs/p4-b9.log` |
| c6, n104e, n104f | b9, TraitWorld 9931561 | the same | **corpus 98 of 103** (X14, Y6, Z9, N13, N14 expected); library 26 of 26; n86, n104 **OK** | `logs/check-c6.log`, `logs/n104_numeric_tier-n104f.log` |
| sagc | b9 | the static check of GC roots, `datatype.c`, `gf.c` | **0 findings** | `logs/sagc-b9.log` |
| f3, port r3 | b9, the port e2d8d44 | E-590 after the review | §1.5 | `logs/forms-*-f3.txt`, `logs/odereport-ftt2p-r3.txt` |
| m2, l4 | b9 against the heads | E-591, E-592 after the review (l2, l3 discarded: m2's cold runs wrote `ODECore`'s images into the depots l2 measured, and left the checked image for l3) | §3 | `logs/measure-m2.txt`, `logs/cold-*-m2.txt` (truncated), `logs/warm-*-m2.txt`, `logs/load-l4.txt` |
| s1, s2, t1 | b9 against the heads | the warm `ODECore` check under the profiler, side by side; a tree profile below the boundary pass's line | §3 | `logs/profside-odecore-s2.log`, `logs/profside-odecore-*-s2.txt` (truncated), `logs/proftree-odecore-ftt2-t1.log` |
| **r3 (`fullrun.sh`)** | b9, TraitWorld 9931561, the port e2d8d44 | the corpus, the library, every gate, the ODE suite, the forks' session check, the four programs trimmed | **corpus 98 of 103** (X14, Y6, Z9, N13, N14 the expected failures of T-193, C-184, T-195, T-200); **library 26 of 26**; **gates 140 of 140** (n72 and n104 among them), **stage gates 9 of 9**; **the ODE suite passes**; **the forks pass**; **the four programs 0 errors each, outputs equal, PNGs equal** (5.3, 8.0, 7.6, 7.2 MB) | `logs/check-r3.log`, `logs/gates-r3.log`, `logs/suites-r3.log`, `logs/tde-r3.log`, `logs/forks-r3.log`, `logs/m-builds-r3.log` |
| closure types | b9, TraitWorld 9931561, then 9396f54 | `experiments/tools/closure_types/` after one `ODECore` check | 9 closure types, 1,977 instances; after the fix 0 | `../../tools/closure_types/logs/closure-types-before.txt`, `-after.txt` |
| p5 | b9, TraitWorld 9931561 | the package check at `ODECore`'s precompile against `check_fully_typed` in a session | 55 against 54: `VectorContinuousCallback(::Any, ::Any, ::IntegerLike)` unread at precompile only (traits T-201) | `logs/p5-a.log`, `logs/p5-a-precompile.txt`, `logs/p5-a-session.txt` |
| m3 | the merge without the fix (`julia-next` 311b2950c3, TraitWorld `unified` 91ad3a7) against the merge with it (b9, TraitWorld 9396f54) | E-591 after the fix | §3 | `logs/measure-m3.txt`, `logs/cold-*-m3.txt` (truncated), `logs/warm-*-m3.txt` |
| **r4 (`fullrun.sh`)** | b9, TraitWorld 9396f54, the port e2d8d44 | the full run with the fix | **corpus 98 of 103** (the same five expected); **library 26 of 26**; **gates 140 of 140**, **stage gates 9 of 9**; **the ODE suite passes**; **the forks pass**; **the four programs 0 errors each, outputs equal, PNGs equal** | `logs/check-r4.log`, `logs/gates-r4.log`, `logs/suites-r4.log`, `logs/tde-r4.log`, `logs/forks-r4.log`, `logs/m-builds-r4.log` |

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
| `profside.sh <tag> [lab]`, `profside.jl`, `profdiff.py <a> <b>`; `proftree.sh`, `proftree.jl` | E-591's attribution: the warm check under the profiler, the heads and the stage; their difference per function; a tree profile below a line |
| `load.sh <tag>` | E-592 (`ODECore`'s image compiled without, then with the check; run it alone on its depots: `measure.sh` writes the same images) |
