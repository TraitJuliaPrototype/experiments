# FT-T1: the surface's first tier (W-192 item (2b))

Stage FT-T1 of W-192, item (2b): the first tier of the fully typed surface `TraitBase` (traits §10.5, §10.6), built on
the design the main session wrote from the study of other languages' standard libraries ([the comparison](../../../writeup/design/other-languages.md)
§14; traits §10.1, §10.4, §10.6; the design note, rule 26). By one Opus agent, no further agent. **Status:** reviewed
([the Opus review of FT-T1](../../../writeup/reviews/2026-12-13-ftt1.md): merge after changes), the main session's decisions
applied (§8), merged. The sections before §8 describe the stage as first built.

| Repository | Branch | Head | Base | Worktree |
|---|---|---|---|---|
| julia | `ftt1`, merged into `next` fa961aba29 | 43038c15eb | `next` e968151ac8 | `wt/ftt1-julia` |
| TraitWorld | `ftt1`, merged into `unified` 4fc42fa | d7ff98f | `unified` fcb56af | `wt/ftt1-tw` |
| experiments | `ftt1`, merged into `main` 371b835 | | `main` df58725 | `wt/ftt1-root/experiments` (a root of its own for `run_all.sh`) |
| writeup | `ftt1-writeup`, merged into `main` | | `main` 7b1f8b8 | `wt/ftt1-writeup` |
| TraitDifferentialEquations | `ftt1`, unchanged but for its manifest (the library at `wt/ftt1-tw`, not committed) | 21a5aa5 | | `wt/ftt1-tde` |

Julia's commits on `ftt1`: 595378f5c8 (Base's declarations), ee813308ce (a declared signature of a type's constructor),
71d55fbb22 (`declared_result_at` where the types do not meet the signature), bf80a686d3 (`ConvertsTo{T}` without kept
forms), 1f234612ea (an analyzer annotation; no generated code changes). Rows 298 to 300 of
[Julia's changes](../../../writeup/design/julia-changes.md) on the writeup branch.

## 1. What each item became

### 1. `convert`'s identity and `ConvertsTo{T}` (traits §10.6; open issue 274; T-196)

- **Base declares `convert(::Type{T}, x::T)::T where {T}`** (`base/declared.jl`). Base's `convert(::Type{T}, x::T) where
  {T} = x` covers every type, so the declaration takes an unbounded variable. It enters `TraitBase` from Base's
  declarations, as every declared function does.
- **The lowering's conversion at a typed place leaves the name check:** `convert` is in the surface by its declaration;
  the special case for the lowering's `convert` (FT-S3's choice 4) is gone.
- **T-196 narrowed:** the identity settles the lowering's conversion of a value already of the type. A conversion to
  another type at concrete types (`x::Float64 = n`, `n::Int`) is in no declaration of `convert`, and `ConvertsTo{T}`'s
  operation at a concrete member is no stop of the check: the check infers Julia's `convert` there.
- **At an open value a conversion outside the identity is a fault** (rule 16: "lies in no declared signature of
  `convert`"), where before it was listed as resting on Base's `convert`. Row T3. That is open issue 274's proposal: a
  "no method" of `convert` stays Julia's failure signal, which a declaration at every type would hide.
- **`ConvertsTo{T}` is Base's** (`Base.ConvertsTo`, exported by BaseTraits and `TraitBase`), declared in Base's image as
  `HasTLength` is: its operation is Base's `convert`, so a library that declared it would add methods of `convert` at
  load. `T` is an input: a type is a member at each target. The operation `convert(::Type{T}, x::ConvertsTo{T})::T` is
  in the compiler's entries and the contract data.
- **Its members are declared by the source type's owner only** (open issue 281 stays Open): Base declares its own
  numbers' conversions that keep the law (a `T` or a raise, lossless where it returns): between the fixed-width integers,
  `Bool` and `BigInt` (raising `InexactError`); the IEEE floats to those integers (raising where the value is no
  integer); the floats' widening; the integers to the floats whose significand holds them (`Int32` to `Float64`, `Int16`
  to `Float32`, `Int8` to `Float16`, …). `Int` is no member of `ConvertsTo{Float64}`: the conversion rounds. A package's
  type joins by its owner's `@implement ConvertsTo{T} S` (gate n102's `Lossy`).
- **No kept forms (T-198, open issue 282):** see §3, "What broke".
- A function that is both an operation and a declared function (`convert`) is judged at the boundary by both kinds of
  entries (`_outside_declarations`).

### 2. Field access and assignment as syntax (traits §10.5)

- The name check admits the lowering's `getproperty` and `setproperty!` (the binding in Julia's own module, as the
  lowering names it). `getproperty` or `setproperty!` written by name stays a use. A qualified name `Base.f` stays a use.
- **A type's own `getproperty` is a use of that method,** at the call level: the package check's frames of Julia's code
  (`surface_calls`) leave out Julia's default `getproperty(x, ::Symbol)` and `setproperty!(x, ::Symbol, v)` and keep a
  type's own (LinearAlgebra's `LU`, gate n103). As every call `surface_calls` lists, it is reported, not refused (traits
  §13: "the calls no declaration settled: reported, their refusal Planned").
- At a value known by its trait, `x.f` was `HasProperty`'s operation or a declared field's read already (the library's
  box methods, not Julia's): unchanged.
- E-583: field access and assignment were 241 of `ODECore`'s 446 uses outside the surface and 15 of `TableCore`'s 55;
  now none (§4).
- **The verdicts on the cores** (the precompile's report, warn mode): the same counts (55 of 128, 3 of 21). Within
  `ODECore`'s report faults change: 13 of rule 16 (`convert` at an open value outside the identity, the design working;
  and `IteratorSize(v)` at a value, outside its declaration at a type: open issue 283, a proposal to declare the value
  forms), 4 "needs a method", 15 more "no method"; one refusal and two "only raises" faults the heads report and the stage
  does not are not traced (`logs/cold-odecore-*-m2.txt`): a question for the review.

### 3. Iteration (traits §10.1, §10.6; T-197 retired)

- **`Iterable{T, S}`:** `T = eltype(Self)`, `S = iterstate(Self)`, `iterate(c)` and `iterate(c, state::S)`, each
  `::Union{Nothing, Tuple{T, S}}`; one pass is promised. `Iterable{T}` is `Iterable{T, S} where S`, Julia's partial
  application, as `HasLength` leaves `L` open: code still writes `Iterable{<:Shape}`.
- **`Reiterable{T, S} <: Iterable{T, S}`:** the repeat clause, as contract text with a law test (§5).
- **`iterstate(T)`** is BaseTraits' function, `Any` unless the member's owner declares it (as `lengthtype` is `Int`
  unless declared). The membership's check compares it with what `iterate(c)` infers (the operation's declared result).
- **Base's members:** `AbstractArray`, `AbstractDict`, `AbstractSet` join `Reiterable{…, Any}`; `AbstractString`
  `Reiterable{Char, Int}` (Base's `iterate(::AbstractString, ::Int)`); `Channel{T}` `Iterable{T, Nothing}`,
  `EachLine` `Iterable{String, Nothing}`, `Iterators.Stateful` `Iterable{E, Nothing}` by its state's pattern, and none of
  them `Reiterable`.
- **`Indexable{T, S} <: (HasTLength{Int}, Reiterable{T, S})`**, and `MutableIndexable{T, S} <: Indexable{T, S}`: a
  supertrait is written with the subtrait's parameters (traits §4.5), so `Indexable` takes `S` too. `AbstractVector{T}`
  is `Indexable{T, Any}`.
- **The uses of `Iterable` checked:** the ports and demonstrators use none of BaseTraits' iteration traits (TraitTables,
  TraitCSV, TraitMakie, TraitDifferentialEquations and the forks' `ColumnCore`: `grep` of `Iterable`, `Indexable`,
  `HasLength`, `Keyed`, `Resizable`, `BaseTraits`, `TraitBase` in their `src/`: none). The library's own code and tests,
  gate n83's `tot4` and gate n101's `countof` iterate once. Nothing moved to `Reiterable`.
- **T-197 retired** (the ledger's row on the writeup branch).

### 4. Base's trait functions declared (traits §10.6; T-193 narrowed)

- **`IteratorSize(::Type)::Union{HasLength, HasShape, IsInfinite, SizeUnknown}`,
  `IteratorEltype(::Type)::Union{HasEltype, EltypeUnknown}`, `IndexStyle(::Type)::Union{IndexLinear, IndexCartesian}`.**
  Each has a method at every type, so each takes an unbounded variable.
- **They are types called as constructors,** and a declared signature was kept only on a function's type: the first
  build failed in Base's image ("a declared signature is of a function"). The fix at the rule (Julia 299): a type's
  constructor is a callable too; its entries, with the callee type `Type{X}`, are kept on `X`'s own TypeName, read by the
  compiler through `declared_typename(ft)` and by the library through `_entries_at(F)`, `_callee_type(f)`,
  `_callee_object(F)`. A constructor's entries and its instances' calls share the TypeName; each reader takes the entries
  whose signature holds the call. Proposal 1 (§6) for compiler §6.8's text.
- **A case analysis:** at an open value the call has the declared union, and a branch or a dispatch on it reads every
  member. Row X15 is now refused by the case analysis (`only_int(::Opaque{1}) has no method`, at `HasShape`), not by a
  branch that folds at the stand-in; row T2 the same in a module restricted to the surface.
- **A member of `HasTLength` whose `IteratorSize` is `SizeUnknown` or `IsInfinite` is refused at its check**
  (`_check_iteratorsize!` in `check.jl`, for `HasTLength`'s contract and every subtrait's). Row T5.
- **The surface:** `TraitBase` takes `IteratorSize`, `IteratorEltype`, `IndexStyle` from their declarations, exports
  `IndexLinear`, `IndexCartesian`, and the iterator traits' values in a submodule, `TraitBase.IteratorTraits` (Base's
  `HasLength`, a value of `IteratorSize`, is not BaseTraits' `HasLength`, the alias of `HasTLength`).
- **T-193 narrowed to code outside the surface:** a module restricted to the surface calls no undeclared function of
  Base (the name check refuses it: row T1, X14 restricted to the surface), and Base's trait functions are declared (row
  T2). **Row X14 itself stays an expected failure:** it is not restricted to the surface, and `something` is still
  undeclared; the task expected X14 to pass, which this tier cannot give without declaring `something`. X15 passes, now
  for the case analysis.

### 5. The laws' tests (traits §10.6, "Laws")

- `check_laws(X, samples) -> Vector{LawFailure}` (BaseTraits, `src/laws.jl`), the laws of `X` and its supertraits over
  sample values: `Iterable` (each item a `T`, each state an `S`, Base's trait functions at their declared values, each
  item an `eltype` where `IteratorEltype` is `HasEltype`); `Reiterable` (two passes the same); `HasTLength` (`length` an
  `L` that counts the items, a finite `IteratorSize`); `Indexable` (each position reads a `T`); `MutableIndexable` (a
  write of its own item reads back, the length kept); `Resizable` (`push!` and `resize!` on a copy); `Keyed` (each
  iterated pair read back by `d[k]`, `haskey`, `get`); `ConvertsTo{T}` (a `T` or a raise, lossless where it returns, the
  identity). A tool's code, behind no hook (gate n36).
- **Gate `n102_laws`** runs it over Base's members (arrays, ranges, views, a `BitVector`, a matrix, dictionaries, sets,
  strings, the three streams; `ConvertsTo` at Base's numbers, `Int`, `Int8`, `Float64`, `BigInt`, `Bool` as targets),
  and its control finds a member that breaks each of three laws (a second pass that differs, a length that miscounts, a
  lossy conversion).

### 6. and 7.: §4 (the uses outside the surface), §5 (the cost), §7 (the runs).

## 2. The choices, each mine, each for the review

1. **`S` is a parameter of `Iterable`,** `Iterable{T, S}`, as the comparison's proposal 9 writes it ("a parameter
   defined by an equation"); `Iterable{T}` is its partial application. Consequence: a box names every parameter:
   `Dynamic{Iterable{Float64}}` is refused ("needs the trait's parameters"), `Dynamic{Iterable{Float64, Any}}` is the box
   (the library's test `bytype.jl` follows); a family membership states `S` (`@implement Iterable{T, Any} Foo{T} where
   {T}`), since a family states its trait's instance with its variables (traits §5.8). Traits §10.1's table writes
   `Iterable{T}`; its text should say `Iterable{T, S}` (for the main session).
2. **`iterstate` is `Any` unless declared.** Base's families by abstract types (`AbstractArray`, `AbstractDict`,
   `AbstractSet`) cannot state one type for their members' states (an `Array`'s `Int`, a generic array's
   `(eachindex(A), state)`), and one instance per member forbids a narrower `S` for `Array` beneath them: they state
   `Any`. So the state is typed by the trait at a member whose owner declares it (a string, a stream, a package's own
   iterator), and at a box it is an existential (the check signature's stand-in). Proposal 2 (§6).
3. **`Indexable` and `MutableIndexable` take `S`**, to refine `Reiterable{T, S}` (a supertrait is written with the
   subtrait's parameters).
4. **`ConvertsTo{T}` is Base's**, declared in `base/declared.jl` beside `HasTLength`, for the reason traits §10.1 gives
   for `IntegerLike` and `HasTLength`. Traits §10.6 names no owner (for the main session).
5. **Base's `ConvertsTo` members** are the conversions above, by the law as §10.6 states it ("lossless where it
   returns"): `Int` to `Float64` rounds silently, so it is out; `Float64` to `Int` raises where it would lose, so it is
   in. The list is a review item: which of Base's conversions keep the law.
6. **`ConvertsTo{T}` without kept forms** (T-198, open issue 282): §3.
7. **A declared signature of a type's constructor** (Julia 299; §1.4). Gate n86 now judges Base's declared
   constructors' methods too (a function's type, `#f`, excluded).
8. **Field access at a type's own `getproperty`** is reported by `surface_calls`, not by the name check (which reads
   names, not types), and not refused (as every call that list holds).
9. **`TraitBase.IteratorTraits`** for the values of `IteratorSize` and `IteratorEltype` (the name clash with BaseTraits'
   `HasLength`).
10. **Gate n86's list** takes 50 entries, each with its reason: 33 methods of the trait functions, `wider` (`Any` where
    inferred with their variables free; one of the declared values at every concrete type: `IteratorSize(Zip{Is})` from
    each `Is`), and 17 methods of `convert`, `vacuous` against the identity (their reading at the meeting raises at the
    stand-in; at every concrete type the call returns its argument: a more specific identity method of Julia's takes it,
    or the method returns `x` where `x isa T`; checked: `convert(T, x) === x` at a value of each family, `BitArray`,
    LinearAlgebra's structured matrices, `SparseVector`, `VecElement`, `Char`, `String`, `Int`).
11. **The corpus runner counts `SurfaceError` as a refusal** (a module in `@enforce_fully_typed` refused at its end by the
    surface check).

## 3. What broke, and how it was fixed

| What | Pattern | Fix | Where |
|---|---|---|---|
| Base's image: "a declared signature is of a function" | Base's trait functions are types called as constructors | a declared signature of a type's constructor (choice 7) | Julia 299 (ee813308ce) |
| gate n86 crashed (signal 11) in rule 10's walk of `convert(::Type{T}, a::AbstractArray) where {T <: Array}` | the first declared result that names a variable met by a check signature Julia's intersection had widened (`Type{T}, Array` for `Type{T}, T`): `declared_result_at` instantiated the result from an empty intersection's unset values | where the types do not meet the signature, the declared result in the signature's variables | Julia 300 (71d55fbb22); `logs/n86-d1.log`, `diag-n86-d1.log`, `diag-n86-d2.log` |
| the ODE program's trimmed build: 4 errors, `convert(Union{Nothing, Interpolant{…}}, interp)` at `ODESolution`'s interpolant field (a value known by its trait); gate n74 refused `ode` and `ode_cb`; TraitMakie's sessions warned of an ambiguity of `convert(::Type{ColorSpec}, x::ColorSpec)` with Base's kept-form forwarder, so the report's and the plot's outputs differed from the binaries' | **a trait whose operation is a function every value reaches cannot have kept forms:** with `convert(::Type{T}, x::Dynamic{<:ConvertsTo{T}})` (and the wrapper's) in Base, Julia's lookup at `convert(U, x::X)`, `x` known by any set, returns the identity's one method with `ambig = true` (a box of `All{X, ConvertsTo{T}}` would meet both), so the inliner leaves it to dispatch and a closed build refuses it. A forwarder at the exact box `Dynamic{ConvertsTo{T}}` alone is still ambiguous (the identity meets it at `T = Any`) | `ConvertsTo{T}` without kept forms (choice 6), recorded as T-198 with its expected failure in gate n103 (a box made at run time has no conversion), and open issue 282 with three proposals | bf80a686d3; `diag_union_convert*.jl`, `logs/diag-union-convert-b4.log`, `diag_convertsto_box.jl`, `logs/diag-convertsto-box-b4.log`; open issue 282 |
| the library's ambiguity test: `convert: Type, Type` | the same forwarders against the library's boxing `convert(::Type{Dynamic{X}}, x)` | gone with the forwarders (a resolving method was added and taken out again) | `src/compiled.jl` |
| the static check of GC roots: 2 findings in `jl_declare_signature` | the helper's result, rooted by its argument, unannotated | `JL_PROPAGATES_ROOT`, `JL_NOTSAFEPOINT` on `declared_callee` (no generated code changes) | 1f234612ea; `logs/sagc-datatype-b4.log`, `-b5.log` (0 findings) |
| the library's tests: three files | a box needs `S` (`Iterable{Float64, Any}`); `Indexable`'s supertraits; `Float64` a member of `ConvertsTo` | the tests follow the design | `test/bytype.jl`, `test/operations.jl` |
| gate n101 | it pinned `convert` outside the surface | `convert`, the trait functions, `Reiterable`, `ConvertsTo` now in its list | `gates/n101_trait_base_surface.jl` |
| gate n72 | its environment (`w159/envs/H/demo`, ignored by git) absent in the stage's root | copied in with the library at `wt/ftt1-tw`, as FT-S3 did | |

No port's source changed: TraitMakie's identity conversions are no longer ambiguous once `ConvertsTo` has no kept forms;
the ODE port's suite and the forks' session check pass.

## 4. The uses outside the surface (E-583)

`forms.sh f1` (`logs/forms-*-f1.txt`): the heads (julia `next` e968151ac8, TraitWorld `unified` fcb56af) and the stage
(julia `ftt1` 71d55fbb22, TraitWorld `ftt1` 278e23e; the name check reads lowered code, so the later commits give the same
counts). Each use is one name at one line.

| | `ODECore` heads | stage | `TableCore` heads | stage |
|---|---|---|---|---|
| uses outside the surface | 446 | **203** | 55 | **39** |
| field access `x.f` | 202 | 0 | 15 | 0 |
| field assignment `x.f = v` | 39 | 0 | 0 | 0 |
| the constructor `IteratorSize` | 2 | 0 | 1 | 0 |
| other syntax (comprehensions, interpolation, destructuring, `end`) | 19 | 19 | 7 | 7 |
| names (`/`, `eachindex`, `isempty`, `:`, `>`, `copy`, `<`, `evalpoly`, `max`, `min`, `sqrt`, …) | 169 | 169 | 31 | 31 |
| other constructors (`Generator`, `LinearIndices`, …), methods added to Julia's functions | 13, 4 | 11, 4 | 1, 0 | 1, 0 |
| methods with a use | 146 | **58** | 17 | **15** |

The next tier the table asks: the numeric trait's names (`/`, `<`, `>`, `max`, `min`, `sqrt`, `abs`: 50 of `ODECore`'s
203), the containers' (`eachindex`, `isempty`, `:`, `copy`, `copyto!`, `zeros`, `sum`), `string` and interpolation.

## 5. The cost (E-584)

`measure.sh m2`: julia `ftt1` 1f234612ea, TraitWorld `ftt1` e9a1185 against the heads (julia `next` e968151ac8,
TraitWorld `unified` fcb56af), one job on csp14c01, load 8.6 to 9.9 of 128, 4 cores. Cold: `gt39.jl`, the package
precompiled twice without and twice with the check. Warm: `timed.jl`, the check three times in one session; run 1 is a
first run in its process.

| | `TableCore` heads | stage | `ODECore` heads | stage |
|---|---|---|---|---|
| precompile without the check | 3.3, 3.3 s | 3.9, 3.8 s | 6.4, 6.4 s | 6.9, 6.9 s |
| precompile with the check | 10.5, 10.6 s | 10.9, 10.8 s | 84.9, 72.9 s | **57.8, 57.6 s** |
| the check warm, run 1 | 11.95 s | 11.73 s | 96.5 s | 79.7 s |
| the check warm, runs 2 and 3 | 2.21, 2.15 s | 2.15, 2.07 s | 57.6, 58.6 s | **45.8, 43.2 s** |
| the image with the check (`.so`) | 1.55 MB | 1.63 MB | 5.85, 5.87 MB | 5.84 MB |
| the image without the check | 1.29 MB | 1.35 MB | 3.79 MB | 3.79 MB |
| entries not fully typed (warn mode); narrowed | 3 of 21; 6 | 3 of 21; 6 | 55 of 128; 152 | 55 of 128; 144 |

- **`ODECore`'s check is 21 % shorter cold** (against the heads' second precompile; the first, 84.9 s, is a first run on
  the node) **and 23 % warm.** The registered criterion was `convert`'s share of Base's time in the warm profile, 37 %:
  most of it, since the identity settles the conversions at typed places; the conversions outside it at concrete types
  are inferred as before (T-196). `TableCore`'s check costs the same: its Base time was `sortperm`, `push!` and
  `string`, none in this tier.
- **The precompile without the check grew by 0.5 to 0.6 s,** and so did the image of `TableCore` without the check
  (65 KB). It is the library's load: `using TraitWorld` takes 1.14 s against 0.69 s (`load.sh l1`, 4 fresh processes
  each), and the stage's Julia with the heads' library 0.69 s (`load2.sh l2`): Base's declarations cost nothing at load.
  A profile of the load (`load_profile.jl`, `logs/load-profile-*-p2.txt`) puts the difference in the activation walk of
  the library's memberships, `jl_memberships_activated` → `jl_membership_dispatch_walk`, 840 samples against 492: the
  iteration traits' memberships of Base's types (`Reiterable` at four abstract types, `Iterable` by supertrait, the three
  streams) each walk the methods that dispatch on them. Recorded as GT-42 with three proposals (Base declares them in its
  image, as `HasTLength`; the walk skips what the image rests on not; measure per membership).
- GT-39's factor: ×2.8 (`TableCore`, 10.85 / 3.85) and ×8.4 (`ODECore`, 57.7 / 6.9), against ×3.2 and ×11.4 on the
  heads on the same node (the larger "without" lowers the stage's factor too).

## 6. Proposals (rules beyond what the references say; not decided)

1. **Compiler §6.8: a declared signature belongs to a callable, a function or a type's constructor,** its entries on the
   function's type's TypeName or on the type's own (Julia 299). §10.6 asks to declare `IteratorSize(::Type)`, which is a
   constructor.
2. **An equation's parameter left to each member of a family:** a family membership by an abstract type that cannot state
   `S` (`AbstractArray`) leaves it to the equation's value at each concrete member, so an `Array`'s state is `Int` by the
   trait. It needs the runtime to compute an instance's parameter from the member's type at a membership query; today a
   family states its trait's whole instance (traits §5.8).
3. **Open issue 282** (written on the writeup branch): (a) the method lookup at a value known by a set counts a kept
   form's method only where the kept form can be a member of the argument's set, in a closed build only the kept forms the
   program makes; (b) `ConvertsTo{T}`'s box converts through a function of the library's own that the operation's call at
   a box reaches, with no method of `convert` at a kept form; (c) measure whether `Equatable`'s kept forms (`==`,
   `isequal`, `hash` at a kept form, FT-S2) leave `==` at a value known by a set to dispatch for the same reason.
4. **Traits §10.1's table:** `Iterable{T, S}`, `Reiterable{T, S}`, `Indexable{T, S} <: (HasTLength{Int}, Reiterable{T,
   S})`, `MutableIndexable{T, S}`; the members' instances as built (§1.3); and `ConvertsTo{T}` Base's (§10.6).

## 7. The runs

Compute nodes, QoS standby, 4 to 32 cores. Builds b1 (failed: a constructor's declaration), b2 ee813308ce 859 s, b3
71d55fbb22, b4 bf80a686d3, b5 1f234612ea (b4 with an analyzer annotation: the same generated code).

| Run | Build | What | Result | Log |
|---|---|---|---|---|
| smoke | b2 | the library loads; Base's declarations; the iteration traits; the laws | all hold | `logs/smoke-s2.log` |
| c1 | b2 | corpus, library, gates n100 to n103, n86, n81, n82 to n85, n19, n93 to n97 | corpus 64 of 69 (T1: the runner; T4: the row's syntax); library 23 of 26; n102 (its control), n86 (signal 11) failed | `logs/check-c1.log` |
| forms f1 | b3 | E-583 | §4 | `logs/forms-*-f1.txt` |
| c2 | b3 | the same | corpus 66 of 69; library 26 of 26; n86 failed (50 entries to list) | `logs/check-c2.log`, `logs/n86-d2.log` |
| s1, s2 | b3 | the suites | the ODE suite passes (s2; s1 had a stale manifest); forks pass; trimmed: `ode` 4 errors, `report` and `plot` outputs differ (ambiguity warnings) | `logs/suites-s1.log`, `-s2.log`, `logs/m-builds-s1.log` |
| all1 | b3 | every gate, stopped at 110 for the rebuild | n72 (environment), n74 (the union convert) failed | `logs/gates-all1.log` |
| c3 | b4 | corpus, library, n100 to n103, n72, n74, n86 | **corpus 67 of 70** (X14, Y6, Z9 the expected failures of T-193, C-184, T-195; T1 to T7 pass); **library 26 of 26**; n100 to n103, n72, n74 pass; n86 then passed alone (`logs/n86-d4.log`) after its selection of constructors was fixed | `logs/check-c3.log` |
| s3 | b4 | the ODE port's suite; the forks' session check; the four programs trimmed | **pass; pass; 0 errors each, each output equal to the session's, the PNGs equal** (4.8, 7.4, 7.0, 6.7 MB) | `logs/suites-s3.log`, `logs/m-builds-s3.log` |
| sagc | b4, b5 | the static check of GC roots, `datatype.c` | 2 findings, then 0 | `logs/sagc-datatype-b*.log` |

| c4 | b5 | the corpus, the library's files | **corpus 67 of 70** (the same three expected failures); **library 26 of 26** | `logs/check-c4.log` |
| all2 | b5 | every gate | **139 of 139 in force (n102, n103 new), stage gates 9 of 9** | `logs/gates-all2.log` |
| m2 | b5 | E-584 | §5 | `logs/measure-m2.txt`, `logs/warm-*-m2.txt`, `logs/cold-*-m2.txt` |
| l1, l2, p2 | b5 | the library's load: heads, stage, the stage's Julia with the heads' library; a profile | 0.69, 1.14, 0.69 s; the activation walk (GT-42) | `logs/load-l1.txt`, `load-l2.txt`, `load-profile-*-p2.txt` |

After the review (§8): builds b6 676dcf4169, b7 43038c15eb (the kept forms' cut).

| Run | Build | What | Result | Log |
|---|---|---|---|---|
| w2 | b5 | the walk's targets by owner | the methods naming the library's sets are its membership methods | `logs/diag_walk-w2.log` |
| c6 | b6 | corpus, library | corpus 77 of 83 (X14, Y6, Z9, U10, U11, U12 the expected failures); library 25 of 26 (`basetraits.jl`'s pairs: the joint method, `logs/diag_amb-a1.log`) | `logs/check-c6.log` |
| all6 | b6 | every gate | 137 of 139 (n102: the review's decisions; n36: the edit hook's run-time sites), stage gates 9 of 9 | `logs/gates-all6.log` |
| g6 | b6 | the load, the walk (E-585, the first cut) | 0.96 s against the heads' 0.68 s; 8 memberships not walked, 27,050 replays | `logs/load-g6-*.txt`, `logs/walk-g6.txt` |
| sagc | b6 | the static check of GC roots, `datatype.c`, `gf.c` | 0 findings | `logs/sagc-b6.log` |
| g7 | b7 | the load, the walk (E-585); `ODECore`'s cold report | 0.629 to 0.646 s against the heads' 0.697 to 0.713 s; 27 of 64 not walked, 15,164 replays; the fault kinds as §8 | `logs/load-g7-*.txt`, `logs/walk-g7.txt`, `logs/cold-odecore-ftt1-g7.txt` |
| c7, c8 | b7 | corpus, library (TraitWorld 81595ee, d7ff98f) | **corpus 77 of 83** (the six expected failures); **library 26 of 26** | `logs/check-c7.log`, `logs/check-c8.log` |
| all7, n36b | b7 | every gate; n36 on d7ff98f | **138 of 139, n36 then passed (1 of 1); stage gates 9 of 9** | `logs/gates-all7.log`, `logs/gates-n36b.log`, `logs/diag_n36b-d2.log` |
| s7 | b7 | the ODE suite, the forks' session check, the four programs trimmed | **pass; pass; 0 errors each, outputs equal, PNGs equal** (4.8, 7.4, 7.0, 6.7 MB; TraitWorld d7ff98f) | `logs/suites-s7.log`, `logs/m-builds-s7.log` |

The suites ran on b4 (bf80a686d3); b5 adds only an analyzer annotation (`JL_PROPAGATES_ROOT`, `JL_NOTSAFEPOINT`), which
changes no generated code. The m-builds log names the tree's head at its start (1f234612ea); its binary was b4's.

## 8. After the review

[The Opus review of FT-T1](../../../writeup/reviews/2026-12-13-ftt1.md) (merge after changes; rows U1 to U13, merged from
`ftt1-review`) and the main session's decisions on it (writeup main 4319807, traits §10.1, §10.6 as written there). Built on
the stage's branches: julia 676dcf4169, 43038c15eb (b6, b7); TraitWorld ff53eb7, 0904952, 81595ee, d7ff98f.

- **H1 (the crash in rule 10's message at a constructor's method):** every reader of the declared entries takes the callee
  called (`_entries_at`, `_callee_object`, `_callee_module`); rows U2, U3 pass. The pattern's tool:
  [`tools/callee_lint`](../../tools/callee_lint/README.md), 4 findings at e9a1185, 0 after.
- **H2 (field access at another package's type, a later `getproperty` by its owner):** the check notes field access at a
  concrete type of another package that is not fully typed as a residual on `getproperty` (`setproperty!`) at that type,
  kept for rule 19's net, and as a key of the reach indexed by the type's TypeName, so a later method of it in a session
  checks the entries again (`_property_key`, `_edit_keys`); row U7 passes (reported to the type's owner).
- **H3 and D6:** the state is no parameter of `Iterable`, `Reiterable`, `Indexable`, `MutableIndexable`; `iterstate` is per
  member, `Any` unless its owner declares it, checked at the membership's check (`_check_iterstate!`); no family states it.
  Row U8 is a pass row: a package's string with a `UInt` state is a member and iterates through `Dynamic{Iterable{Char}}`.
- **H4: a deviation row,** traits T-199 (an associated parameter read at its box, so a same-type operation is a call at a box
  and a value known only by its trait). Not small: the fix is a stand-in under the bound that the compiler takes as a
  member of `IntegerLike`. It comes first in the numeric tier. Rows U10 (also `==` outside `IntegerLike`'s contract, D7),
  U11, U12 are its expected failures.
- **D9:** Base's floats out of `ConvertsTo`'s integer targets (Julia 302); `check_laws`' conversion law under `isequal`
  (`NaN32` to `Float64` passes, `-0.0` to `0` fails); gate n102 follows.
- **D4, D7, D10** wait for the tiers that build `Ordered`, the numeric hierarchy and `string`; this tier builds none of them.
- **Choice 6:** no kept forms is the interim; a box of `ConvertsTo{T}`, or of an intersection with it, is refused where it is
  made (`ArgumentError` naming T-198; Julia 302). The library's box of a `Callable` from a function met it as an ambiguity
  (`basetraits.jl`'s pairs): the joint method, the library's, refuses the same way (rule 3). Open issue 282 (b) Planned.
- **Choice 9:** `@trait_module surface = M` binds the surface's names (`using M`); `TraitBase` exports `IteratorTraits`.
- **Choice 10:** gate n86 runs `convert(typeof(x), x) === x` at a value of each family its `vacuous` entries name.
- **GT-42, built and closed** (E-585): an image's activation does not walk a membership whose member is a set of the image or
  a pattern bounded by one (compiler §5.5, Julia 301). The review's proposal (walk only the methods of earlier images) is not
  sound: the methods that name the library's sets are its membership methods, which the index leaves out
  (`diag_walk_targets.jl`, `logs/diag_walk-w2.log`), so the replays are of Base's methods with a variable bound by another
  argument and of methods at Base's sets, which a membership of the image does change. The first cut (b6) took a kept form
  only where its bounded variable is the outermost one and left out 8 memberships: 0.96 s. The second (b7) takes a direct
  parameter bounded by such a set: 27 of 64 left out, 15,164 replays (29,981 before; the heads 17,861), the load 0.629 to
  0.646 s against the heads' 0.697 to 0.713 s (two runs of 4 processes, `logs/load-g7-*.txt`, `logs/walk-g7.txt`).
- **`ODECore`'s changed fault kinds** (the review's §8; `fault_kinds.sh`, the heads' m2 report against b7's g7): the new
  `<` (4) and `<=` (2) refusals are not H4. They are at `x::Int < y` with `y` an argument typed by an abstract type that is no
  set (`Real` in `step!`, `Integer` in `VectorContinuousCallback`), already a rule 7 fault: Base's promotion converts `y` by
  `convert(Real, y)`, now read at the identity's declared result `Real`, and the comparison after it is unresolved. The heads
  reported the same sites one call earlier (`convert(` 4 to 2, "only raises" 80 to 74; the new "no method"s of `step!` and
  `Int64(` follow from it). The `getproperty` refusals (12 to 16) are at the heads' sites (field access at a box of a trait
  without `HasProperty`: `core_problem`, `parameters_at`, `parameter_values`, `_mass_matrix`, `_again`,
  `_user_jacobian`); no site is new.

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`. The scripts resolve the
root as `wt/ftt1-root`, which links every directory of the workspace but `experiments`; each setting has a depot of its
own (`wt/ftt1-depot-<setting>`).

| Script | What |
|---|---|
| `build.sh <label>` | build `wt/ftt1-julia` |
| `smoke.jl` | the library loads; Base's declarations; the iteration traits; the laws |
| `check.sh <label> [corpus] [lib] [gate patterns…]` | the corpus (`-v`), the library's 26 files, the given gates |
| `gates.sh <label> [pattern…]` | every gate (no pattern) with the stage's gates |
| `suites.sh <label> [tde forks mbuilds]`, `m-builds.sh` | the ODE port's suite (`wt/ftt1-tde`), the forks' session check (`env-forks`), the four programs trimmed (`env-demo`) |
| `forms.sh <tag>`, `forms.jl` | E-583: the uses of `TableCore` and `ODECore` outside `TraitBase`, heads and stage |
| `measure.sh <tag>`, `timed.jl`, `gt39.jl` | E-584: warm (the check three times in a session) and cold (two precompiles with and without the check), heads and stage, one job |
| `diag_n86.jl`, `diag_n86b.jl` | the crash in rule 10's walk (Julia 300) |
| `diag_union_convert*.jl`, `diag_convertsto_box.jl` | the union conversion at a trait value and `ConvertsTo`'s kept forms (T-198, open issue 282) |
