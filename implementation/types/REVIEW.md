# Review of the type side of the design (E-1014)

- **Build:** Julia `memr-juliab` b0e918e1c4, the library `unified` 6abfa9a. Plain Julia is v1.13.2.
- **Every result is from a run.** `P21` is `probes/p21_….jl` with its output `logs/p21_….log`; `V01` and `V02` ran on plain Julia. How to run: `README.md`.
- **Other languages:** a claim cites the page I read, or says "from memory".
- **Not mine:** the counts cited as E-1012 are `../uni/README.md`'s. My list from before I read our record is `FIRST-LIST.md`.

## Verdict

1. The union problem is one case of four. The check reads a type variable as one type that values have. Julia binds a variable inside a type to anything under its bound: a union, a trait, an abstract type, a box.
2. Do not build the proposal (finding 1149). It repairs one of three things the check assumes, still needs the check at the call's own types, and its answer for numbers is an accident of Base.
3. Recommended: make what the check assumes the rule. In fully typed code a variable stands for one type that values have; a call that binds it to anything else is a fault at the caller's line; a method that takes mixed elements writes them in its signature. The reference says this of boxes already.
4. Elsewhere three places carry weight. A membership is judged by what the compiler happens to infer, and kept by refusing other packages' methods. Julia's own code on types assumes a tree, and a vector literal of two members hangs the session. `Callable` holds of every function.
5. Sound where I tested: which method is more specific, the diagonal rule, the refusal of bounds by abstract types, associated types at unions, promotion against `Self`, signatures that state mixed elements.

## Part A. Unions and bounds

### The root

Terms. A *type variable* is the `T` of `where {T <: X}`; `X` is its *bound*. *One type that values have* is a type such as `Float64`: no union, no abstract type, no trait. The check reads each method once, with every variable at a *stand-in*, a made-up type of that kind (traits §14.1).

That reading assumes three things of the type a variable stands for:

1. **The contract holds of it as `Self`.** Two values of `T` can be added; `zero(T)` exists.
2. **A value typed `T` has the type `T`.** So `[x]` is a `Vector{T}`, and `g(a::T, b::T)` takes two of them.
3. **What the trait states of it has one answer,** an element type for instance.

A declared member that values have gives all three. `<:` gives none of them for a union, a trait, an abstract type or a box, and Julia binds the `T` of `Vector{T}`, `Type{T}` or `Pair2{T}` to any of these.

GT-44 names this root rightly. It misses that the box is the same case and has the rule already. Traits §14.1: a variable checked at a stand-in of one type "is never bound at a kept form: a caller's binding there is refused at the caller". The union, the trait and the abstract type have no such sentence. P27 gives one method, `add2(v::Vector{T})::T where {T<:Additive} = v[1] + v[2]`, a checked caller per binding. `Meters` and `Seconds` are members with no `+` between them.

| `T` is bound to | The checked caller | `fully_typed(add2, …)` | The run |
|---|---|---|---|
| `Dynamic{Additive}`, a box | passes, with result `Union{}` | 1 call without a method | `MethodError` |
| `Additive`, the trait | refused: "`_promote(x::BigFloat, y::All{Additive, Number})` … does not build" | 11 calls without a method | `MethodError` at mixed elements |
| `Union{Meters,Seconds}` | passes | fully typed | `MethodError` |
| `Union{Int,Float64}` | passes | fully typed | runs |
| `Meters` | passes | fully typed | runs |

Four bindings that are not one type get four answers, and none is the reference's sentence. P21 has the whole chain at the union: the package passes, a fully typed caller passes, a program that calls the caller is reported fully typed, and the run raises inside the checked package.

Assumption 2 fails where assumption 1 holds (P23). At `Union{Int,Float64}` every pair of parts has a `+`.
- `viapick(v) = pick(v[1], v[2])`, with `pick(a::T, b::T)`, passes, its checked caller passes, and the run raises `MethodError`.
- `keep(v)` makes `w = [v[1]]` and pushes the rest. It passes, and returns other values than it was given: `2.0` comes back as the `Int` `2`, `2^60+1` comes back rounded, `2.5` raises `InexactError`. Plain Julia does the same (V02). Every call in `keep` has a method, so no rule that asks for methods sees it.

### The proposal: a union satisfies a bound where the contract holds of it

**Right in it** is the reading: a bound on a variable speaks of one type. Swift, of a variable bound to a box: "Each instance of that box type might have a different type at runtime, so even though the underlying type conforms to `Costume`, the box does not" (SE-0352, read). Rust lets a box stand for its trait only where no method uses "`Self` except in the type of the receiver" (Reference, "Dyn compatibility", read).

**Wrong with it as a rule:**
- **Not sound alone.** `Union{Int,Float64}` is where its probe says the contract holds; `viapick` passes there and raises. Its own table leaves 45 of 79 wrong calls.
- **It adds nothing beside the check at the call's own types.** By E-1012 that check refuses all 140 wrong calls and 32 of 1,440 right ones. The proposal refuses 34 wrong calls and 142 of 779 right ones.
- **Its answer for numbers is luck.** `zero(Union{Int,Float64})` is `0` because Base's fallback converts the literal `0`, and `0` is an `Int`. `zero(Union{Float32,Float64})` and `zero(Union{Int8,Int16})` raise (P24; V02 the same). The addendum's `Arithmetic` and `IntegerLike` rows hold for this reason; its `FloatLike` row fails for it, in methods that never call `zero`. And `+` leaves `Union{Float64,BigInt}`: only running each pair finds that.
- **Nobody declared it.** A membership has an owner, a world, a check and tested laws. This one is worked out at a call from the methods there are. For a user's types nobody defines `zero(::Type{Union{Meters,Seconds}})`, so a trait with an operation on the type itself never holds of their union.
- **One signature, two answers.** In a script the call runs. In a package it is a fault, for a reason (`zero` of a union) that is not in the method. Dispatch still says the method applies.
- **Associated types need no new rule.** A union whose parts state different element types matches no method today; one whose parts agree matches and runs (P24).

### The decided rule: a call at a union is checked at its own types (finding 1118)

Sound once its gaps are closed; P21 and P23 pass through one on this build (finding 1141). But it is the check of C++ templates and of Crystal: "all types in the union must respond to the method, otherwise a compile-time error is given" (Crystal's reference, "Union types", read). The callee's body is read again at each caller's types. So:
- a signature no longer says what the method takes;
- the fault names a line in another package (in P27, Base's `_promote` at a `BigFloat`);
- a new version of the callee can refuse a caller that passed.

The session notes ask whether this weakens "fully typed packages compose". Yes, at every call it applies to: there a package's pass is not final. And it speaks of unions only.

### The alternatives

| Alternative | Refuses, of what works today | Plain code | How it is taught | Code |
|---|---|---|---|---|
| 1. A variable binds only to one type, in dispatch | Every call with a `Vector` of a union or an abstract type into a `where T` method | Broken: no `Vector{Any}` into `f(v::Vector{T}) where T` | "`T` is one type", but `Vector{<:X}` differs from Julia's | Subtyping in C, where B2 finds the design weakest |
| 2. A mark, or two kinds of variable. **Recommended, in its smallest form** | In fully typed code: a call that binds a variable to a union, trait, abstract type or box, unless the method states that type. All 1,440 right random calls of E-1012, until callees state it | None: dispatch and `<:` stay | "`T` is one type. For mixed elements, write the type." As Rust and Swift | The fault at the caller: tens of lines (judgement). Stated types are read today (P25). A general mark: E-1012's second reading, 192 lines, some readings do not end |
| 3. The bound as a predicate beside the set (Rust) | As 2, unless the union is declared a member | None | `<:X` means two things; "a trait is an abstract type" is lost at variables | `@implement X Union{A,B}`: who owns a union? `n` members have `2^n` |
| 4. Operations over mixed members: `+(a::X, b::X)::X` | Nothing. Results are typed by the trait, not by `T` | None: it is `Number` with promotion | A second kind of contract beside `Self` | Base's numeric traits a second time. Rust's form: `Add<Rhs = Self>` with `type Output` (std, read) |
| 5. Nothing but the decided rule | 32 of 1,440 right random calls | None | "Checked again where a union is passed" | Tens of lines, and E-1012's second gap |
| 6. Mine: Julia's rule decides. One type where the diagonal rule makes it so; inside a type, any type under the bound | At the definition, each method that combines two elements of a `Vector{T}`: a quarter of right calls by E-1012, for callers at one type too | None | True of Julia, not what authors mean | The second reading for every method |

Row 6 is sound and needs no mark. I do not recommend it: it refuses too much where code is written. It is close to the checkpoint's rule. The proposal is judged above and has no row.

### Recommendation

**One rule, where a variable gets its type.** In fully typed code a variable that the check reads at a stand-in of one type is bound only to one type that values have. A call, or a type written with braces (`Pair2{Union{…}}`), that binds it to a union, a trait, an abstract type or a box is a fault at that line. The message says what `T` would be, and the way out: convert the container, or call a method that states the mixed type.

- **It is the reference's sentence on boxes, widened** to anything that is not one type that values have. One rule replaces three. P27 shows it is not built for the box either.
- **No body is read twice.** A callee's pass is true as it stands for fully typed callers: by induction over their calls every variable is one type. A plain caller is not checked, as today.
- **A method takes mixed elements by writing them:** `Vector{Union{Missing,T}}`, `Vector{Additive}`, `Vector{Dynamic{X}}`. The check reads these soundly now: it refuses `v[1] + v[2]` and passes `-v[1]` (P25).
- **`Option{T}` (finding 1148) stands and carries more.** It is one type with memberships of its own, so it binds a variable. P13, P15 and P17 support it.
- **The decided rule is then no rule of fully typed code.** In a script Julia runs the call as today.
- **The hundreds of right calls come back where somebody says so.** First the callee: by E-1012, 211 of 338 entries, and three quarters of the right random calls, pass the reading at mixed elements as they are. A mark for "any types under `X`" lets them say it. For the rest the trait says it (row 4). Both can wait for a count.

**What would show it wrong:**
- With `Option` in, a count on the ports of the calls, not the entries, in fully typed code that bind a variable to a union, a trait or a box. If they are many and their callees cannot state the type, the decided rule is the practical one and GT-44 stands as written.
- A checked package that raises `MethodError` from a variable's type while every binding keeps the rule. Then the root is not this one.
- The reading at mixed elements cannot be made to end, or takes wrong calls for a reason of principle. Then only fixed stated types remain, and row 4 comes first.
- Authors mark most of their variables. Then the default is the wrong way round, and row 6 is right.

## Part B. Elsewhere, in order of weight

### B1. A membership is judged by what the compiler infers, and kept by refusing other packages' methods

- **The rule** (traits §5.10, §5.11): each method that serves an operation infers a result inside the declared one; a later method that would change that is refused before it exists.
- **The program** (P12). Package A: `sz(b::Box) = weight(b.x)`, the field `x::Any`. `weight` is package F's, three methods, each an `Int`. `Box` joins `Sized`, whose `sz` returns an `Int`. Package B defines `F.weight(::B.Mine) = 4`: its own type, an `Int`.
- **The result.** B does not load: `ImplementError`, "it infers its result as Any, outside the declared Int64". P05 has it in one module; plain Julia takes the method there and `sz` returns 4 (V01). With the result written on A's method (`sz2(b)::Int`), B's method is accepted.
- **Kind:** a fault. Julia's inference stops reading at four methods, so the rule is true by a tuning number of the compiler. A third package pays, with a message about a type it does not know.
- **Others:** in Rust a method in an `impl` states its result, checked there against the trait (from memory).
- **The repair and its price:** the declared result is asserted in the serving method when the type joins, as if written; only a result that cannot be inside is refused. Price: a test at run time where inference proves nothing, and an error at the call instead of at `@implement`.

### B2. Julia's code on types assumes a tree; with members that join later the order is none

- **The rule:** a trait is an abstract type; "a membership adds subtype answers, never type equalities".
- **The programs.**
  - P22: `struct D <: X end`, and `struct S end; @implement X S`. `[S(), D()]` never returns; nor do `typejoin(S, D)` and `map(identity, Any[S(), D()])`. Base's `typejoin` (`promotion.jl:109`) asks `S <: X`, hears yes, and walks `S`'s declared supertypes for `X`, which is not among them.
  - P22: `[D(), D2()]` is a `Vector{X}`; `[S(), S2()]` is a `Vector{Any}`. How a type joined shows.
  - P02, P11: `Union{X,S} == X` is true, `Vector{Union{X,S}} == Vector{X}` is false, and a `Dict` keyed by one misses the other. Over 75 types, one chain where `<:` is not transitive, and six pairs of methods where dispatch and `<:` then disagree.
  - E-1012 met a third: a type intersection that did not return.
- **Kind:** the hang is a fault with a pattern: code that takes `a <: B` to mean "`B` is on `a`'s declared chain". The rest is a tension that stays. A set that can grow has no least type above two members, and cannot equal a union over itself, or a type's identity would change when a member joins.
- **Others:** Rust and Swift do not order types by their traits; a literal of two types is an error or needs the boxed type written (from memory).
- **The repair and its price:** joins and `==` read declared supertypes only, as normal forms do. Then `Union{X,S} == X` is false, and a literal of mixed members is a `Vector{Any}` unless one writes `X[…]`.

### B3. `Callable` holds of every function

- **The programs** (P10, P13). `typeof(sin) <: Callable{Tuple{String},Missing}` is true; the library says so in a warning. The claim is tested when a box is made, by asking for one method that takes the whole argument type. So `dbl`, with a method for `Float64` and one for `Missing`, cannot be boxed at `(Union{Float64,Missing}) -> …`, though `map` over the column works; the message says "ambiguous". A box at `(Real) -> Real` is not taken where `(Int) -> Real` is asked.
- **Kind:** a missing rule on a tension that stays: a Julia function is a set of methods, and its result is a question to inference. It is also a third reading of a union: per part at a call, a subset at a bound, one covering method here.
- **Others:** Rust's `Fn(A) -> R` fixes the result as an associated type of the implementation at that `A` (from memory).
- **The repair and its price:** one test for the trait and the box: a function is a member at `(A) -> R` where a declared signature says so. An undeclared function, most of Julia, then passes only through a box that checks each call.

### B4. An associated type stated by an equation is checked once

- **The programs.** P04: `Bag` joins `Iterable{Float64}`; later `Base.eltype(::Type{Bag}) = Float32` is accepted. Then `Bag <: Iterable{Float64}`, `eltype(Bag) == Float32`, and one method sees `(T, eltype(xs)) == (Float64, Float32)`. P24: the check does not use the equation: `elt(v::Vector{C})::Type{T} where {T, C<:Iterable{T}} = eltype(C)` is refused, though right for every member.
- **Kind:** a fault and a gap. Sound beside it: a family's equation that disagrees is found at first use (P04).
- **Others:** Rust's associated type is written in the `impl`, once (from memory).
- **The repair:** the membership closes the equation's function at the member, as it closes an operation. Small.

### B5. Variables have no kinds

- **The program** (P06). `nd(a::Array{T,N})::Int where {T,N} = N` is refused, though right for every array. `pv(::Val{T}) = length(Vector{T}())` passes, and `pv(Val(1))` raises `TypeError`. The stand-in is always a type.
- **Kind:** a missing rule. Julia's variables stand for types and for values, and `Array{T,N}` declares no kind.
- **Others:** Rust declares it, `const N: usize`: "all instances of the item must be instantiated with a value of the given type" (Reference, "Const generics", read).
- **The repair:** a kind per parameter of a declared type, read by the check; Base's arrays first.

### Smaller

- `fully_typed(f, types)` answers "fully typed" at a signature no method takes (P26, P24).
- A result declared at `Union{Int,Float64}` is refused: "left to dispatch: `convert(Type{Union{Float64, Int64}}, Any)`" (P25, `m4`). It stands in the way of stating mixed numbers.
- `Vector{<:Additive}` is read as one type per element, and `v[1] + v[2]` passes there (P25, `m6`). The recommendation covers it.
- `typeintersect` at a conditional membership is above the meet (25 pairs, P11). On the safe side.
- `Vector{Union{T,Missing}}` leaves `T` undefined at a `Vector{Missing}` (P15; plain Julia too). `Option{T}` ends it.
- After `delete_membership(Sh, C)` a `Vector{Sh}` still holds its `C`s; `v[1] isa Sh` is false at the prompt and true in compiled code (P09). A tension that stays while the function exists; it is a tool for development and should be said to be one.

## Where the design is sound

- **Which method is more specific.** A closed type beats a trait in nine shapes of signature; two more are ambiguous as in plain Julia (P03). Over 75 types `morespecific` never holds both ways and never against a strict subtype (P11).
- **Two laws of the order.** `Union{A,B} <: C` exactly where both parts are; `x isa T` exactly where `typeof(x) <: T` (P11, no violation).
- **The diagonal rule under a trait bound.** `addt((Meters(1), Seconds(2)))` and `addv(Meters(1), Seconds(2))` have no method (P21), as in plain Julia (V01).
- **Bounds by abstract types** are refused, and two variables under one trait are not mixed (P16).
- **Promotion against `Self`.** `inc(x::T)::T where {T<:IntegerLike} = x + 1` does not pass, rightly: `Int8(1) + 1` is an `Int64` (P16).
- **Associated types at a union** (P24), and **signatures that state mixed elements** (P25).

## What I did not look at

Package images and precompilation (every probe ran in one session). Worlds, beyond P09. The engine's code, beyond how it is called. The design of `Option`, beyond its line in the findings. The ports: I counted nothing there. Speed. Intersections `All{…}`, beyond the pairs in P02 and P11. Mojo and Haskell: nothing read, nothing claimed.
