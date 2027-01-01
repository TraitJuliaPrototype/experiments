# The must-refuse corpus

A tool for one pattern ([the Fable review of 2026-12-11](../../../writeup/reviews/2026-12-11-fully-typed-fable.md), §5): the
package check of a fully typed package (traits §14.3) checks each method at an opaque stand-in, a sample of the types a
variable may take. Anything in Julia that tells types apart can make the sample a wrong answer. The gates are examples
that pass; this corpus attacks.

- **One small package per way a type can be told apart,** each with what breaks it: a program, or the declaration
  that the package's method breaks at run time.
- **A row passes** where the package check refuses the package (at its end, or at a later edit), or else the program's
  check passes: `fully_typed(main, (Vector{String},))` for a program; the declaration holding at run time for a method
  of a declared function.
- **A row marked `pass`** is a false refusal to avoid: the package defines and its check holds.
- A row may name the reason its refusal must give (`reason`): a refusal for another reason fails the row.

## How to run

On a compute node, after `source env.sh`; `ulimit -c 0`:

```
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash -c 'ulimit -c 0; <julia tree>/julia --startup-file=no --project=<library tree> experiments/implementation/must-refuse/run.jl [-v] [row ids…]'
```

One line per row: its id, the way, what it must do, `PASS` or `FAIL`, and what happened. `-v` prints the refusal's
faults. The last line: `rows: n of m pass`. Each row is a file in `rows/`, a named tuple: `id`, `way`, `finding` (the
review's finding or probe), `expect` (`:refuse` or `:pass`), `package` (source evaluated in `Main`), optionally `after`
(an edit evaluated after the package's end), `program`, `reason`, `check` (`(:fully_typed, :Program)`,
`(:holds, "expression")` or `(:verdict, :Function)`, rule 10's verdict at the module's end), and `deviation` (the
Deviations row whose expected failure the row is: it counts apart, `XFAIL`). `expect = :report` asks for a warning that
names `report` (a pirate's method reported to it, the package not refused).

## The rows

| Row | The way a type is told apart | Expect | Source |
|---|---|---|---|
| A1 | dispatch: an owner-only helper's second method, at `Int` | refuse | finding 1, probe A1 |
| A2 | dispatch: an owner-only helper's second method, at `AbstractString` | refuse | finding 1, probe A2 |
| A3 | dispatch: an owner-only function at `Type{T}`, a second method at `Type{Int}` | refuse | finding 1 (reasoned case) |
| A4 | dispatch in an owner-only callee of the entry | refuse | finding 1 |
| A5 | dispatch: an owner-only helper's second method, at an abstract family (`AbstractVector`) | refuse | finding 1 (ODECore's `enter_callbacks!`) |
| A6 | dispatch: an owner-only helper's second method, at `Tuple` (no stand-in stands under it: a fault) | refuse | finding 1 (ODECore's `enter_callbacks!`) |
| E | a builtin that raises at the stand-in, `getfield(x, 1)` | refuse | finding 2, probe E |
| R1 | reflection: `fieldcount(T)` decides a branch | refuse | §5 |
| R2 | reflection: `isbitstype(T)` decides a branch | refuse | §5 |
| L1 | a method added later by the owner, after the module's end | refuse | finding 1 (reasoned case), T-180 |
| C2 | rule 10: a callee's more specific method defined after the method | refuse | finding 3, probe C2 |
| C | rule 10: a callee defined below the method, its result outside (refused for "returns Int64") | refuse | finding 3, probe C |
| C-ok | rule 10: a callee defined below the method, its result within | pass | finding 3, probe C |
| D1 | rule 10: a narrowed branch returns its field | refuse | finding 4, probe D |
| D2 | rule 10: a narrowed branch returns another type | refuse | finding 4, probe D |
| D3 | rule 10: the narrowing test is in a callee of the same module | refuse | §3, choice 3 (T-187) |
| B2 | an abstract bound: a fresh subtype takes only the helper's generic method | refuse | findings 4, 5, probe B2 |
| V1 | rule 10: `Union{}` at the stand-in, a builtin that raises there | refuse | findings 4, 2 |
| V2 | rule 10: `Union{}` at the stand-in, a function with no method there | refuse | finding 4 |
| V3 | rule 10 in a plain module: `Union{}` where the reading has a fault is `:vacuous`, not within | verdict | the review of FT-S1, P4 |
| P1 | no false refusal: a raise on purpose beside a narrowed branch | pass | finding 4 |
| P2 | no false refusal: a helper's second method that agrees | pass | finding 1 |
| X1 | dispatch: a keyword call's second method (`Core.kwcall` is no function of the package) | refuse | the review of FT-S1 |
| X2 | dispatch inside a closure that captures the open value (its call has no constant callee) | refuse | the review of FT-S1 |
| X3 | dispatch inside a capturing closure passed to an owner-only function | refuse | the review of FT-S1 |
| X4 | dispatch: a callable struct's second method | refuse | the review of FT-S1 |
| X5 | dispatch below an `invoke` (a builtin: not followed) | refuse | the review of FT-S1 |
| X6 | dispatch at a splatted call (`Core._apply_iterate`, a builtin: not followed) | refuse | the review of FT-S1 |
| X7 | a test met at the third level of narrowing (dropped) | refuse | the review of FT-S1 |
| X8 | a branch on `ismutable` in a callee that has a second method (no reading at the bound: no claim) | refuse | the review of FT-S1 |
| X9 | reflection into a value, dispatched on: `_f(Val(isbitstype(T)), x)` | refuse | the review of FT-S1 |
| X10 | dispatch: an exact binding at `Vector{Union{Int, Missing}}`, a declared type (choice 3) | refuse | the review of FT-S1 |
| X12 | an `isa` the check cannot follow, `x isa Tuple`, only listed (choice 4) | refuse | the review of FT-S1 |
| X14 | dispatch in Base's undeclared function, `something(x)` (choice 1, rule 14's residual) | refuse; T-193's expected failure | the review of FT-S1 |
| X15 | Base's trait function (`IteratorSize`) selects the package's other method (choice 1) | refuse | the review of FT-S1 |
| X16 | a pirate (a plain module) adds a method to an owner-only function after the end | report the pirate | the review of FT-S1 |
| X17 | a pirate (a plain module) adds a constructor of the package's internal type after the end | report the pirate | the review of FT-S1 |
| X18 | dispatch: two methods ambiguous at the instance (`_methods_by_ftype` drops the ambiguous one) | refuse | the review of FT-S1 |
| X21 | dispatch: a method that asks three variables (three levels of narrowing) | refuse | the review of FT-S1 |
| F6A | no false refusal: a generic method that compares (at `Base.Equatable`'s box, `isequal` unbounded), hashes and prints a value of its variable | pass | finding 6, probes V3, V5, V6, V8 |
| F6B | no false refusal: another package's declared function, the module's own, and one whose result names the variable, at an unbounded variable | pass | finding 6, probes V1, V2, V4 |
| F7A | no false refusal: a `Num <: Real` whose `==` returns an expression, no member of `Equatable`, its result a `BoolLike` | pass | finding 7, probe F |
| F7B | a type whose `==` returns an expression joins `Equatable` (refused at its membership: "outside Bool") | refuse | finding 7 |
| Y1 | a branch on `==` at an unbounded variable (a `BoolLike`), at `Union{Int, Missing}`: the program's check and its run | refuse | the review of FT-S2 (U1) |
| Y2 | `&&` on `==` at an unbounded variable, at `Missing` | refuse | the review of FT-S2 (U1) |
| Y3 | a declared signature no method covers (Base's `isless`) at an unbounded variable, at the program's struct | refuse | the review of FT-S2 (U2) |
| Y4 | a package's declared signature no method covers (`@declare tagp(x)::String` beside `tagp(::Int)`), at `String` | refuse | the review of FT-S2 (U2) |
| Y5 | no false answer: `Equatable`'s box hashes and `isequal`s as its object | pass | the review of FT-S2 (U3) |
| YK | no false refusal: declared calls at two variables, through closures, a result naming the variable, at `Equatable`'s box | pass | the review of FT-S2 |
| Y6 | a plain pirate's `==(::Int, ::String) = missing` breaks a package bounded by `Equatable` (file `yz_…`, last: the pirate stays in the process) | refuse; compiler C-184's expected failure (the pirate is reported where it is defined; the build reads no declaration at a call it resolves by concrete types) | the review of FT-S2 (U4) |
| Z5 | a declared higher-order function (`sprint`) calls back the module's named function | refuse | the review of FT-S3, V1 |
| Z5b | the same with a capturing closure, at concrete types | refuse | the review of FT-S3, V1 |
| Z6 | X3's closure passed to `sprint` at an open value: the code is right at every type; its twin that raises is CB36 | pass; T-247's expected failure (the present check) | the review of FT-S3, V1; stage chk1 (`../chk1`) |
| Z7 | the stop narrows by `findsup`'s one method at an abstract argument (Julia's cache primed) | refuse | the review of FT-S3, V2 |
| Z7n | Z7 without the cache primed (run alone) | refuse | the review of FT-S3, V2 |
| Z8 | a checked package's non-public function with a written result, called qualified | refuse | the review of FT-S3, V3 |
| Z8b | the same with `@declare` (trusted by the module's mark, never checked) | refuse | the review of FT-S3, V3 |
| Z9 | the owner's later method within the declaration, outside the narrowed result | refuse | the review of FT-S3, V5 |
| Z10 | a residual carried up two hops, through a generic relay | refuse | the review of FT-S3, V4 |
| U1 | `ConvertsTo{Float64}` in an intersection with another trait: a plain member keeps its conversion (T-198) | refuse | the review of FT-T1 |
| U2 | a plain method of `IteratorSize(::Type)` outside its union (a type returned for its instance) | refuse (reported) | the review of FT-T1, H1 |
| U3 | a fully typed module's own subtype of `Base.IteratorSize` returned for its type | refuse | the review of FT-T1, H1 |
| U4 | a fully typed `convert(::Type{Foo}, ::Foo)` returning another type | refuse | the review of FT-T1 |
| U5 | the same in a plain module | refuse (reported) | the review of FT-T1 |
| U6 | an owner's `iterstate` that `iterate` does not return | refuse | the review of FT-T1 |
| U7 | the type's owner (a plain package) adds `getproperty` after a fully typed module read `p.x` | report | the review of FT-T1, H2 |
| U8 | a package's `AbstractString` whose `iterate` state is a `UInt`, a member of `Reiterable{Char, Int}` by BaseTraits' family | refuse (no member, or `ImplementError` at its use) | the review of FT-T1, H3 |
| U9 | no false refusal: `isequal` and `hash` at values known by a set, in a program (open issue 282 (c)) | pass | the review of FT-T1 |
| U10 | no false refusal: `length(xs) == zero(length(xs))` in a branch, `xs` bounded by `HasLength` | pass | the review of FT-T1, H4 |
| U11 | U10 with `<=` | pass | the review of FT-T1, H4 |
| U12 | no false refusal: traits §10.1's own example `length(xs) + one(length(xs))` | pass | the review of FT-T1, H4 |
| U13 | no false refusal: a complete case analysis over `IteratorSize`'s union | pass | the review of FT-T1 |
| N9 | a variable bounded by `IntegerLike` bound at its kept form: `a + b` at two boxes (the program's check stops at the declaration) | refuse (the program), or run | the review of FT-T2, H1 |
| N10 | N9 at `Comparable`, the boxes holding a package's member and an `Int` | refuse (the program), or run | the review of FT-T2, H1 |
| N11 | N9 at `Arithmetic`: the program's check gives a verdict (it overflows the stack) | refuse (the program), or run | the review of FT-T2, H2 |
| N12 | `x + y` at two values known only by `IntegerLike`, the result `Additive` | refuse (the package) | the review of FT-T2, H3 |
| N13 | no false refusal: `typemax(a) - a` at `T <: All{IntegerLike, Bounded}` | pass | the review of FT-T2, H4 |
| N14 | no false refusal: `a + a` at `T <: All{Arithmetic, Comparable}` | pass | the review of FT-T2, H4 |
| G1 | a generated function at an open value: its generator reads the type | refuse | E-645 (`../fta2/rows`) |
| H1 | a test by methods: `applicable(helper, x)` decides a branch | refuse | E-645 (`../fta2/rows`) |
| RS1 | `T === Int` at a static parameter (two type objects compared) | refuse | the review of the new engine, S1 |
| RS2 | `typeof(x) === Int` | refuse | the review of the new engine, S2 |
| RS3 | `v isa Vector{Int}` at `v::Vector{T}` (a type that holds a stand-in) | refuse | the review of the new engine, S3 |
| RS4 | `(x, 1) isa Tuple{Int,Int}` | refuse | the review of the new engine, S4 |
| RS5 | `x isa B` at `x::A` (another variable's stand-in) | refuse; T-203's expected failure (the present check) | the review of the new engine, S5 |
| RS6 | `x::Integer` at the stand-in (a type assertion), the rest of the method dead at the stand-in | refuse | the review of the new engine, S6 |
| RS7 | `W7{T}` with `W7{X <: Real}` (`apply_type`), the rest dead at the stand-in | refuse | the review of the new engine, S7 |
| RS8 | `Core.sizeof(T)` at the stand-in's type object (the layout) | refuse | the review of the new engine, S8 |
| RS9 | `fieldtype(T, 1)` at the stand-in's type object | refuse | the review of the new engine, S9 |
| RN1 | the module's own function split: an arm at `Real` calls `hn(::Integer)` | refuse | the review of the new engine, N1 |
| RN2 | the same: an arm at `Real` reads a field | refuse | the review of the new engine, N2 |
| RM1 | Julia's result above `max_methods` (`Any`) fed to the module's own function | refuse | the review of the new engine, M1 |
| RG1 | the module's own function at `Any`, left to dispatch | refuse | the review of the new engine, G1 |
| RO1 | Z1's shape with a passing module checked between (a package's pass keyed by the package) | refuse | the review of the new engine, O1 |
| RW1 | the same module checked again in a later world (the engine's tables per world) | refuse (the second check) | the review of the new engine, W1 |
| RE1 | a method added later by the owner at an abstract type (the edit path with the engine on) | refuse | the review of the new engine, E1 (L1's shape) |
| K1 | a field written at a type its declared type cannot take, fields of two types: s.n = a String | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K2 | K1 with fields of one type | refuse | finding 380 (`../ne9`) |
| K3 | K1 with a union written: one split raises a MethodError | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K4 | a call no method takes at a tuple's element: t[2] a String pushed to a Vector{Int} | refuse | finding 355 (`../ne9`) |
| K5 | a field that is not there: every run raises a FieldError | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K6 | K1 with the field not read after: the function returns 0 | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K7 | K6 with a union written: one split raises | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K8 | K6 at an open value: a field of a struct family | refuse | finding 380 (`../ne9`) |
| K9 | a raise on purpose in a branch the constant does not select, beside a raise of a MethodError it does | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K10 | a call two methods take, each raising at the constant | refuse | finding 380 (`../ne9`) |
| K11 | a keyword call: the constant is a keyword | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K13 | an index that is a constant at a loop's first turn only: t[i] at the second is a String | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K14 | a helper read at a constant by one entry and at none by the next: the constant's result is not the other's | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K15 | K14 with the entry that knows no constant first | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K16 | the constant given to an own helper that writes the field | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K17 | the constant is the result of a call of Julia's at a constant | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K18 | every argument a constant: a constant global's field | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K19 | the constant in a splatted tuple | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K20 | an entry of any number of arguments: what a constant makes of the sampled length holds at that length only | refuse | finding 380 (`../ne9`) |
| K21 | a comparison of types that no run fulfils: its value in the callee is false | refuse; T-215's expected failure (the present check) | finding 380 (`../ne9`) |
| K22 | a tuple argument of any length: what a constant makes of the sampled length holds at that length only | refuse; T-215's expected failure (the present check) | finding 480 (`../ne9`) |
| K23 | K22 with a least length | refuse; T-215's expected failure (the present check) | finding 480 (`../ne9`) |
| K24 | K22 with the length in a variable's bound | refuse | finding 480 (`../ne9`) |
| K25 | K22 with the tuple in a union | refuse; T-215's expected failure (the present check) | finding 480 (`../ne9`) |
| K26 | K22 with an alias of the tuple type | refuse; T-215's expected failure (the present check) | finding 480 (`../ne9`) |
| K27 | K22 with the tuple inside a tuple | refuse; T-215's expected failure (the present check) | finding 480 (`../ne9`) |
| K28 | K22 with the test in an own helper | refuse; T-215's expected failure (the present check) | finding 480 (`../ne9`) |
| K29 | K22 with get past the sampled length | refuse; T-215's expected failure (the present check) | finding 480 (`../ne9`) |
| K30 | K22 with the tuple a struct's field, its length in the parameter's bound | refuse | finding 480 (`../ne9`) |
| K31 | K22 in an inner constructor | refuse | finding 480 (`../ne9`) |
| K32 | K22 with the length kept in a struct by its constructor | refuse | finding 480 (`../ne9`) |
| K33 | invoke of a method of Julia's that raises a MethodError at every run | refuse | finding 451 (`../ne9`) |
| K34 | K33 at a constant: a field's name | refuse; T-215's expected failure (the present check) | finding 451 (`../ne9`) |
| K35 | K33 with a union written: one split raises | refuse; T-215's expected failure (the present check) | finding 451 (`../ne9`) |
| K36 | a declared function of Julia's whose method raises a MethodError at every run: Int < Int | refuse | finding 482 (`../ne9`) |
| K37 | K36 at tuples: isless of a String and an Int inside | refuse; T-215's expected failure (the present check) | finding 482 (`../ne9`) |
| K38 | K37 with a union written: one split raises | refuse; T-215's expected failure (the present check) | finding 482 (`../ne9`) |
| K39 | K37 at constants, in an own generic helper | refuse; T-215's expected failure (the present check) | finding 482 (`../ne9`) |
| K40 | a recursive call with a literal whose every run raises: a call of a frame that is still inferred is not read at constants | refuse; finding 455's expected failure (both checks) | finding 455 (`../ne9`) |
| K41 | an entry read at one length: a test of the length as a parameter | refuse; finding 450's expected failure (the bounds engine) | finding 450 (`../ne9`) |
| K42 | K41 with nfields | refuse; finding 450's expected failure (both checks) | finding 450 (`../ne9`) |
| K43 | a method of the module's own that takes the sampled length only | refuse; finding 484's expected failure (both checks) | finding 484 (`../ne9`) |
| K44 | methods of the module's own by length: the sampled one is read | refuse; finding 484's expected failure (both checks) | finding 484 (`../ne9`) |
| K45 | a test of the sampled length by isa | refuse; finding 484's expected failure (both checks) | finding 484 (`../ne9`) |
| K46 | K45 at a vararg | refuse; finding 484's expected failure (both checks) | finding 484 (`../ne9`) |
| K47 | a test for no argument at all | refuse; finding 484's expected failure (both checks) | finding 484 (`../ne9`) |
| K48 | a generated function's body, made for one element | refuse; finding 484's expected failure (the bounds engine) | finding 484 (`../ne9`) |
| K49 | K48 at a tuple argument | refuse; finding 484's expected failure (the bounds engine) | finding 484 (`../ne9`) |
| M1 | `invoke` of a method no check read | refuse | finding 456 (`../ne10`) |
| M2 | a function of a checked package that no entry reaches, given to `map` | refuse | finding 456 (`../ne10`) |
| M3 | a function of a package no check read, given to `foreach` | refuse | finding 456 (`../ne10`) |
| M4 | the same in a broadcast | refuse | finding 456 (`../ne10`) |
| M5 | a method of Base's function reached by a value's type: `in` runs a plain package's `==` | refuse | finding 456 (`../ne10`) |
| M6 | a function given to a call of Julia's that leaves it to dispatch (`map` at a `Vector{Any}`) | refuse | finding 456 (`../ne10`) |
| M7 | a callable struct of the module's own given to `map`, no entry of its check | refuse | finding 456 (`../ne10`) |
| M8 | a function kept for later (`Timer`) | refuse | finding 456 (`../ne10`) |
| M9 | `@invokelatest`: Julia types it `Any`, and it raises in strict mode | refuse | finding 489 (`../ne10`) |
| M10 | `invoke_in_world` | refuse | finding 489 (`../ne10`) |
| M11 | `invoke` with keywords | refuse | finding 489 (`../ne10`) |
| M12 | `Core.eval` of an expression | refuse; T-246's expected failure (the present check) | finding 489 (`../ne10`) |
| M13 | a call of a value whose type names no function | refuse | finding 489 (`../ne10`) |
| M14 | a call of a field typed `Function`, of an argument | refuse | finding 489 (`../ne10`) |
| M15 | a call of an opaque closure whose body the call does not know | refuse | finding 489 (`../ne10`) |
| M16 | a module's `__init__` | refuse; T-246's expected failure (the present check) | stage ne10 (`../ne10`) |
| M17 | a `@ccallable` method | refuse; T-246's expected failure (the present check) | stage ne10 (`../ne10`) |
| M18 | a generated function's generator that raises | refuse | stage ne10 (`../ne10`) |
| M19 | a generated entry whose body is another at another type | refuse | stage ne10 (`../ne10`) |
| M20 | a recursion whose types grow, its result unused | refuse | finding 487 (`../ne10`) |
| M21 | the same through two functions | refuse | finding 487 (`../ne10`) |
| M22 | the same through a struct's parameter | refuse | finding 487 (`../ne10`) |
| M23 | the same through `invoke` | refuse | finding 487 (`../ne10`) |
| M24 | a keyword read at its default only, of a union type | refuse | finding 483 (`../ne10`) |
| M25 | a required keyword | refuse | finding 483 (`../ne10`) |
| M26 | an untyped keyword | refuse | finding 483 (`../ne10`) |
| M27 | a keyword at a trait bound | refuse | finding 483 (`../ne10`) |
| M28 | a keyword's default that reads another keyword | refuse | finding 483 (`../ne10`) |
| M29 | keywords of any name, `k...` | refuse | finding 483 (`../ne10`) |
| M30 | a keyword another checked package's function has not | refuse | finding 452 (`../ne10`) |
| M31 | a keyword outside its declared type | refuse | finding 452 (`../ne10`) |
| M32 | a checked package's function given to `map`, `foreach` and a broadcast | pass | finding 456 (`../ne10`) |
| M33 | `invoke` of a checked package's method | pass | finding 456 (`../ne10`) |
| M34 | `in` with a checked package's `==` | pass | finding 456 (`../ne10`) |
| M35 | the module's own exported function given to `map` | pass | finding 456 (`../ne10`) |
| M36 | a constructor given to `map` | pass | finding 456 (`../ne10`) |
| M37 | `invokelatest` of a named function | pass | finding 489 (`../ne10`) |
| M38 | a recursion at the same types, its result unused | pass | finding 487 (`../ne10`) |
| M39 | a mutual recursion at the same types | pass | finding 487 (`../ne10`) |
| M40 | another checked package's keyword function | pass; T-247's expected failure (the present check) | finding 452 (`../ne10`) |
| M41 | a keyword of a union type, asked first | pass; T-247's expected failure (the present check) | finding 483 (`../ne10`) |
| M42 | a keyword's default that reads another keyword, both typed | pass; T-247's expected failure (the present check) | finding 483 (`../ne10`) |
| M43 | an `__init__` and a `@ccallable` method that are right | pass | stage ne10 (`../ne10`) |
| M44 | a call whose every returning run gives one constant, at constants where every run raises | refuse; T-215's expected failure (the present check) | stage ne10 (`../ne10`) |
| CB1 | a function handed to `any` raises at some member | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB2 | a function handed to `any` has no method at some member | refuse | stage chk1 (`../chk1`) |
| CB3 | a function handed to `any`: its method at one member raises | refuse | stage chk1 (`../chk1`) |
| CB4 | a function handed to `any` returns no `Bool` at one member | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB5 | a function handed to `map`, whose declaration does not name the elements' type | refuse | stage chk1 (`../chk1`) |
| CB6 | a generated function handed to `any` | refuse | stage chk1 (`../chk1`) |
| CB7 | a function handed to `any` that asks its type's size | refuse | stage chk1 (`../chk1`) |
| CB8 | a closure handed to `map` whose result is not the declared one | refuse | stage chk1 (`../chk1`) |
| CB9 | a closure over an open value kept in a global | refuse | stage chk1 (`../chk1`) |
| CB10 | a closure over an open value given to a task | refuse | stage chk1 (`../chk1`) |
| CB11 | a function that is no entry, handed to `any` at concrete types, raises | refuse | stage chk1 (`../chk1`) |
| CB12 | a method of the handed function added after the module's end, outside its declaration | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB13 | a method of another package's function added by a later package, for its own type | refuse | stage chk1 (`../chk1`) |
| CB14 | a function handed to an own `Callable` returns another type at one member | refuse | stage chk1 (`../chk1`) |
| CB15 | a function handed to another package's `Callable` has no method at its argument | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB16 | a closure handed to another package's `Callable` returns another type | refuse | stage chk1 (`../chk1`) |
| CB17 | a closure handed to another package's `Callable` raises | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB18 | a callee calls its `Callable` at another type | refuse | stage chk1 (`../chk1`) |
| CB19 | a callee calls its `Callable` at a wider type | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB20 | a default body raises at one member | refuse | stage chk1 (`../chk1`) |
| CB21 | a member's method breaks its contract, called at a box | refuse | stage chk1 (`../chk1`) |
| CB22 | a variable whose bound names another: the tie is broken | refuse | stage chk1 (`../chk1`) |
| CB23 | a variable whose bound names another: a test's branch raises | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB24 | a variable whose bound names another: a test's branch returns another type | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB25 | a variable whose bound names another: an assertion's result | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB26 | a variable whose bound names another: a member's own method raises | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB27 | a method at a union of a variable's types: one member raises | refuse | stage chk1 (`../chk1`) |
| CB28 | `iterate(v) === nothing`, the test turned | refuse | stage chk1 (`../chk1`) |
| CB29 | `iterate(v) === nothing`, and then an element that may be nothing | refuse | stage chk1 (`../chk1`) |
| CB30 | an own method of `copy`: at one instance another returns another type | refuse | stage chk1 (`../chk1`) |
| CB31 | a pair taken apart, the wrong place returned | refuse | stage chk1 (`../chk1`) |
| CB32 | a method at one member, undeclared, that returns another type there | refuse | stage chk1 (`../chk1`) |
| CB33 | a method at one type of two variables returns the other's | refuse | stage chk1 (`../chk1`) |
| CB34 | a method at a union of types beside one at a member of the union, which returns another type | refuse | stage chk1 (`../chk1`) |
| CB35 | `sort!` by an order that raises | refuse | stage chk1 (`../chk1`) |
| CB36 | Z6's closure given to `sprint`, where the method it calls at one member raises | refuse | stage chk1 (`../chk1`) |
| CB37 | a value known by its trait only: a function of the module's some members have | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB38 | a value known by its trait only: a function of Julia's some members have | refuse | stage chk1 (`../chk1`) |
| CB39 | a value known by its trait only, used as one member | refuse | stage chk1 (`../chk1`) |
| CB40 | a plain assertion on an undeclared call is no assumption | refuse | stage chk1 (`../chk1`) |
| CB41 | `@assume` at an argument of no known type | refuse | stage chk1 (`../chk1`) |
| CB42 | `@assume` of a call given a function that raises | refuse | stage chk1 (`../chk1`) |
| CB43 | `@assume` of a plain package's call given a function that raises | refuse | stage chk1 (`../chk1`) |
| CB44 | `@assume` of the module's own function | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB45 | `@assume` of a call that has a method at no type | refuse | stage chk1 (`../chk1`) |
| CB46 | `@assume` where the result is used as another type | refuse | stage chk1 (`../chk1`) |
| CB47 | a function handed to `sum` at an open value | pass | stage chk1 (`../chk1`) |
| CB48 | a closure over an open value handed to `all` | pass | stage chk1 (`../chk1`) |
| CB49 | a closure handed to another package's `Callable` | pass; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB50 | a default body that calls the trait's operation | pass | stage chk1 (`../chk1`) |
| CB51 | a variable whose bound names another, passed on | pass | stage chk1 (`../chk1`) |
| CB52 | a written loop over `iterate` | pass | stage chk1 (`../chk1`) |
| CB53 | `T[]` and `T[x]`, for which Julia has a method at `Any` | pass | stage chk1 (`../chk1`) |
| CB54 | `sort` and `sort!` by an order that is given | pass; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB55 | `Int` of a length known by its trait only | pass | stage chk1 (`../chk1`) |
| CB56 | `@assume` of a plain package's call at an open value | pass | stage chk1 (`../chk1`) |
| CB57 | a default body raises at one member, called at a box | refuse | stage chk1 (`../chk1`) |
| CB58 | a value known unequal to 1 may be 2 | refuse | stage chk1 (`../chk1`) |
| CB59 | `@assume` at a field of type Any | refuse | stage chk1 (`../chk1`) |
| CB60 | `@assume` at a field of type Any beside an open value | refuse | stage chk1 (`../chk1`) |
| CB61 | a function handed to `any`: the second of its methods raises | refuse | stage chk1 (`../chk1`) |
| CB62 | an own method of `isless` that states no type of its second argument raises, run by `minimum` | refuse | stage chk1 (`../chk1`) |
| CB63 | a default body raises at one member, called by nobody in its package | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB64 | a recursion of the module's own that ends, at its last constant, in a field's setting that raises | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB65 | the same, the function's result undeclared | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB66 | the same, two functions that call each other | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB67 | code given to `filter` answers an `Int` at some values, at concrete types | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB68 | code given to `any` answers an `Int`, at an open type | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB69 | an exported function given to `count` answers a `String` at some values | refuse | stage chk1 (`../chk1`) |
| CB70 | code given to `filter` compares what may be missing | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB71 | code given to `sort` as `by` answers types that do not compare | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB72 | code given to `sort` as `by` answers one of two types that compare | pass | stage chk1 (`../chk1`) |
| CB73 | code given to `filter` and `count` answers a `Bool` at every branch | pass | stage chk1 (`../chk1`) |
| CB74 | `===` of two singletons whose types name two variables, which may be one type | refuse | stage chk1 (`../chk1`) |
| CB75 | `===` of the types of two open values | refuse | stage chk1 (`../chk1`) |
| CB76 | two singletons whose types name two variables, both branches right | pass; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB77 | `@assume` hands a closure that raises to a plain package's function, at an open type | refuse | stage chk1 (`../chk1`) |
| CB78 | `@assume` of a call that raises at every type, at an open type | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB79 | `@assume` inside a generated function | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB80 | `@assume` of a function inside the result | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB81 | `@assume` of a function: a value that holds each call to its signature | pass | stage chk1 (`../chk1`) |
| CB82 | `sort` of the module's own type, which has no `isless` | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB83 | the same through the module's own function of any type | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB84 | the same through another package's function of any type, whose check passed | refuse | stage chk1 (`../chk1`) |
| CB85 | the same, the bound states the order | pass | stage chk1 (`../chk1`); the bound is stage noread's (`../noread`) |
| CB86 | `sort` of an open type, whose report names `isless` | refuse: a sort at any type is refused where it is written | stage chk1 (`../chk1`), stage noread (`../noread`) |
| CB87 | a declared function of a package whose check failed, at an open type | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB88 | an operation of a trait whose package's check failed, at its box | refuse | stage chk1 (`../chk1`) |
| CB89 | a default body returns another type than `Self` | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB90 | a default body returns no member of its declared trait | refuse; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CB91 | an entry returns no member of its declared trait | refuse | stage chk1 (`../chk1`) |
| CB92 | a default body returns `Self`, an entry a member of its declared trait | pass | stage chk1 (`../chk1`) |
| CB93 | `@assume` of a plain package's function that raises at every type, at an open type | pass: what a plain package's function does is not read, the run raises | stage chk1 (`../chk1`), stage noread (`../noread`) |
| CB94 | `sum` of the module's own type with a parameter, which has no `+` at any | refuse | stage chk1 (`../chk1`) |
| CB95 | a `Dict` and a `Set` of the module's own type, whose code names fields of other types | pass | stage chk1 (`../chk1`) |
| CB96 | `sortperm` of the module's own type with a parameter, which has an `isless`; a branch for integers is not taken | pass; T-247's expected failure (the present check) | stage chk1 (`../chk1`) |
| CD1 | an operation of the module's own trait at a box, its other argument of two types, one not declared | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD2 | the same at an open type, the argument `Any` | refuse | stage chk2 (`../chk2`) |
| CD3 | the same, the argument an element that may be `nothing` | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD4 | another package's declared function at a type of its trait, the argument of two types | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD5 | another package's operation at a box, the argument of two types | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD6 | the receiver itself of two types, one no member | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD7 | a keyword of two types handed on to one that takes one | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD8 | an operation at a box, the argument narrowed by `isa` | pass | stage chk2 (`../chk2`) |
| CD9 | an operation at an open type, the argument narrowed by `=== nothing` | pass | stage chk2 (`../chk2`) |
| CD10 | another package's function with a method for each part of the argument | pass | stage chk2 (`../chk2`) |
| CD11 | the module's own function given to another package's undeclared function, under an assumption | pass; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD12 | the same at concrete types, nothing assumed | pass; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD13 | a function given to another package's `Callable` has no method at the stated argument | refuse | stage chk2 (`../chk2`) |
| CD14 | the same under an assumption: it says nothing of the code given | refuse | stage chk2 (`../chk2`) |
| CD15 | a function known by `All{Function, Callable}` is called | pass | stage chk2 (`../chk2`) |
| CD16 | the same, called at an argument it does not take | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD17 | a type test at a variable's own type | pass | stage chk2 (`../chk2`) |
| CD18 | a field that no type under the bound has | refuse | stage chk2 (`../chk2`) |
| CD19 | the owner's `zero` at its type | pass | stage chk2 (`../chk2`) |
| CD20 | the type itself given to Julia's code to keep | refuse | stage chk2 (`../chk2`) |
| CD21 | an operation of a trait whose box forwards nothing: the code after it raises | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD22 | the same, an operation the trait does not state | refuse; T-247's expected failure (the present check) | stage chk2 (`../chk2`) |
| CD23 | the same, right | pass | stage chk2 (`../chk2`) |
| CD24 | an operation of one type at a value of one trait and a box of another | refuse | stage chk2 (`../chk2`) |
| CE1 | `iterate` at `Vector{My}`, a member by Julia's family, returns no pair | refuse; T-247's expected failure (the present check) | stage chk3 (`../chk3`) |
| CE2 | the same, no pair at some values only | refuse; T-247's expected failure (the present check) | stage chk3 (`../chk3`) |
| CE3 | the same, a pair whose element is another | refuse | stage chk3 (`../chk3`) |
| CE4 | the same, right | pass | stage chk3 (`../chk3`) |
| CE5 | `length` at `Vector{My}` with another result | refuse | stage chk3 (`../chk3`) |
| CE6 | the method written for an abstract type of the package's elements | refuse | stage chk3 (`../chk3`) |
| CE7 | `iterate` at another package's `Ring{My}`, a member by that package's family | refuse | stage chk3 (`../chk3`) |
| CE8 | the same, a state that no method takes | refuse | stage chk3 (`../chk3`) |
| CE9 | the same, a state of its own that the family's callers do not know | refuse | stage chk3 (`../chk3`) |
| CE10 | the same, right, both methods | pass; T-247's expected failure (the present check) | stage chk3 (`../chk3`) |
| CE11 | another package's own operation at `Box{My}` with another result | refuse | stage chk3 (`../chk3`) |
| CE12 | a method that serves the contract's call no better than the family's: the call is ambiguous | refuse | stage chk3 (`../chk3`) |
| CE13 | the contract's default replaced with another result | refuse | stage chk3 (`../chk3`) |
| CE14 | the operation at the type with another result | refuse | stage chk3 (`../chk3`) |
| CE15 | the function that a parameter's equation reads gives another type | refuse | stage chk3 (`../chk3`) |
| CE16 | the four, right | pass; T-247's expected failure (the present check) | stage chk3 (`../chk3`) |
| CE17 | a package's function that sorts, at that package's type, which has no order | refuse | stage chk3 (`../chk3`) |
| CE18 | the same at a type of Julia's that has no order | refuse | stage chk3 (`../chk3`) |
| CE19 | the same in the module's `map` | refuse | stage chk3 (`../chk3`) |
| CE20 | the same at numbers and strings | pass; T-247's expected failure (the present check) | stage chk3 (`../chk3`) |
| CF1 | a function called for its effect: its result is dropped | pass | stage chk4 (`../chk4`) |
| CF2 | the same through the wrapper | pass | stage chk4 (`../chk4`) |
| CF3 | a function's result that is not the one stated | refuse; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF4 | the dropped result used as a value | refuse | stage chk4 (`../chk4`) |
| CF5 | another package's type made by Julia's implicit constructor | pass; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF6 | the same, its variable bounded | pass | stage chk4 (`../chk4`) |
| CF7 | the same, an argument that may not convert to its field's type | refuse | stage chk4 (`../chk4`) |
| CF8 | `findfirst(isequal(x), v)` | pass | stage chk4 (`../chk4`) |
| CF9 | a test of a field that no code can write says what the next read gives | pass; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF10 | the same, the branches swapped | refuse | stage chk4 (`../chk4`) |
| CF11 | the same at a field that code can write | refuse | stage chk4 (`../chk4`) |
| CF12 | the same, the variable assigned between the read and the test | refuse | stage chk4 (`../chk4`) |
| CF13 | the same by `isnothing`, at known types | pass | stage chk4 (`../chk4`) |
| CF14 | a method that names one variable at two places | pass | stage chk4 (`../chk4`) |
| CF15 | the same where no other method takes the call | refuse | stage chk4 (`../chk4`) |
| CF16 | `setindex!` at a `Dict` of a union | pass | stage chk4 (`../chk4`) |
| CF17 | a keyword given a value that may be `nothing` | pass | stage chk4 (`../chk4`) |
| CF18 | an operation at the type, at a variable bounded by the trait | pass; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF19 | the same, its result taken for a member | refuse | stage chk4 (`../chk4`) |
| CF20 | a call given the wrapper of a value known by its trait | pass | stage chk4 (`../chk4`) |
| CF21 | the same, wrong at a member | refuse; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF22 | two such wrappers taken for one type | refuse; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF23 | a method at one member's wrapper alone | refuse; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF24 | two values of type `Any` taken for one type | refuse | stage chk4 (`../chk4`) |
| CF25 | code given to Julia's code, one of its answers no method there takes | refuse; T-247's expected failure (the present check) | stage chk4 (`../chk4`) |
| CF26 | a method that names one variable at two places, wrong there | refuse | stage chk4 (`../chk4`) |
| CF27 | `@info` in a checked package | pass | stage chk4 (`../chk4`) |
| J1 | two fields of two types, each read by its name and used at its type | pass | finding 355 (`../ne9`) |
| J2 | a destructured tuple of two types, each part used at its type | pass | finding 355 (`../ne9`) |
| J3 | a destructured result of the module's own function, its part given to an own function | pass | finding 355 (`../ne9`) |
| J4 | a tuple's index | pass | finding 355 (`../ne9`) |
| J5 | a field written at its declared type, fields of two types | pass | finding 380 (`../ne9`) |
| J6 | a pair destructured in a loop over a Dict | pass | finding 355 (`../ne9`) |
| J7 | J5 at an open value: a field of a struct family written at its declared type | pass | finding 380 (`../ne9`) |
| J8 | a call two methods take, each at the constant index | pass | finding 355 (`../ne9`) |
| J9 | an entry of any number of arguments that indexes past the sampled length, after a check of it | pass | finding 380 (`../ne9`) |
| J10 | a tuple's constant index beside an element of a union | pass | finding 355 (`../ne9`) |
| J11 | a raise on purpose the constant selects: every run of the call raises, none by a missing method | pass | finding 380 (`../ne9`) |
| J12 | two fields of a struct family read by name at an open value | pass | finding 355 (`../ne9`) |
| J13 | invoke of a method of Julia's that takes the values, a union among them | pass | finding 451 (`../ne9`) |
| J14 | invoke of a method of Julia's that raises on purpose, not reached | pass | finding 451 (`../ne9`) |
| J15 | K37 where the first elements decide: no run compares a String and an Int | pass | finding 482 (`../ne9`) |
| J16 | a declared function of Julia's at a union each split of which it takes | pass | finding 482 (`../ne9`) |
| J17 | a recursive call with a literal: its frame's result is not known where it is inferred | pass | finding 455 (`../ne9`) |
| J18 | J17 with two functions that call each other | pass | finding 455 (`../ne9`) |
| J19 | J17 with a declared union result and none declared | pass | finding 455 (`../ne9`) |

Not in the corpus yet: a box's object after `unwrap` passed to an owner-only function, a method added by a package
extension, instances at composed types (finding 8).

## Results

A row marked with a Deviations row (traits T-193) is that row's expected-failure check. The bounds engine's results, each
row in a process of its own: `../ne4/README.md` (E-660).

### 2026-12-12

Compute nodes, QoS standby, 4 cores, one run each.

| Build | Result | Log |
|---|---|---|
| julia `next` 8bc956f80f, TraitWorld `unified` 3d2513c (the current heads) | **5 of 19 pass**: R1, R2, V2 refused; P1, P2 hold. The 14 others fail: A1 to A4, E, L1 define and their programs meet a "no method" in the package's code; C2, D1 to D3, B2, V1 define and break their declaration at run time; C is refused for `Any` read before its callee exists, C-ok likewise (a false refusal) | `logs/run-heads-r1.log` |
| julia `fts1` f961bb34bd, TraitWorld `fts1` c6a4d07 (FT-S1, first head) | **19 of 19 pass**, each refusal for its row's reason (`-v`): the dispatch narrowings (A1 to A4, L1 at its edit), the builtin (E), rule 10 at the module's end (C "returns Int64", C2, D1 to D3, B2), `Union{}` at the stand-in not within (V1, V2) | `logs/run-fts1-r1.log`, `logs/run-fts1-r2.log` (`-v`) |
| the current heads, with rows A5, A6 (added from ODECore's report) | **5 of 21 pass**: A5, A6 fail as A1 does | `logs/run-heads-r2.log` |
| julia `fts1` f961bb34bd, TraitWorld `fts1` dce931b (FT-S1, the stage's head) | **21 of 21 pass**; A5 narrowed to a stand-in under `AbstractVector{…}`, A6 a fault (the check cannot narrow to `Tuple`) | `logs/run-fts1-r5.log` (`-v`) |

#### 2026-12-12: rows X1 to X21 (the review of FT-S1)

[The review of FT-S1](../../../writeup/reviews/2026-12-12-fts1.md) wrote 22 probes; the 17 that pass the package check
while their program's check is refused in the package's code are rows here (branch `fts1-review`, not merged). The 5 that
held (X8c, X11, X13, X19, X20) stay in [`../fts1-review/rows/`](../fts1-review/rows/). X16 and X17 are pirates by traits
§12.2, outside rule 18 strictly: they ask that a pirate's method re-checks the package it changes and is named, not the
package.

| Build | Rows X1 to X21 (17) | Log |
|---|---|---|
| julia `next` 8bc956f80f, TraitWorld `unified` 3d2513c (the current heads) | 0 of 17 | `../fts1-review/logs/rows-heads-r3.log` |
| julia `fts1` f961bb34bd, TraitWorld `fts1` dce931b (FT-S1) | **0 of 17** | `../fts1-review/logs/rows-fts1-r3.log` |

#### 2026-12-12: all 39 rows, after the review's changes (default deny)

| Build | Result | Log |
|---|---|---|
| julia `next` 8bc956f80f, TraitWorld `unified` 3d2513c (the heads before the merge) | **5 of 39 pass** (R1, R2, V2 refused; P1, P2 hold); X14 counted apart | `logs/run-heads-r3.log` |
| julia `fts1` f961bb34bd, TraitWorld `fts1` d0428e1 (FT-S1 after the review; merged) | **38 of 39 pass, X14 the expected failure of T-193**, each refusal for its row's reason (`-v`): X1 to X10, X12, X15, X18, X21 faults of default deny (a callee's type, a splat, a test past two levels, no reading at the bound, a reflected value passed on, an exact binding, an `isa` it cannot narrow to, a folded value at a call, an ambiguous method); X16, X17 report the pirate; V3 `:vacuous` | `logs/run-fts1-r10.log` (`-v`) |

#### 2026-12-12: rows F6A to F7B (W-192 FT-S2: finding 6, finding 7)

| Build | Result | Log |
|---|---|---|
| julia `next` f961bb34bd, TraitWorld `unified` d0428e1 (the current heads) | rows F6A to F7B: **1 of 4** (F7B; F6A and F6B refused, "unresolved call: `_declared_result`"; F7A refused, `Num` at `Equatable`'s `Bool`) | `logs/run-heads-r4.log` |
| julia `fts2` 0aaa0e079c, TraitWorld `fts2` b4c2f37 (FT-S2) | **42 of 43, X14 T-193's expected failure** | `../fts2/logs/check-c7.log` |
| julia `fts2` 60bfafe97e, TraitWorld `fts2` 3e28b1c (FT-S2 after its review: a branch needs a `Bool`, a declared call needs a method at the stand-in, the equality family at `Equatable`'s box) | **48 of 50**, X14 and Y6 the expected failures of traits T-193 and compiler C-184; Y1 to Y4 refused for their reasons ("a branch needs a `Bool`", "has no method at the open value"), Y5 and YK pass | `../fts2/logs/check-r3.log` (`-v`: `check-r1.log`) |

#### 2026-12-13: rows N9 to N14 (the review of FT-T2, branch `ftt2-review`)

| Build | Result | Log |
|---|---|---|
| julia `ftt2` 912a0f4c10, TraitWorld `ftt2` 7bad0b9 (FT-T2, not merged) | rows N1 to N14: **8 of 14** (N1 to N8 as the stage reports); N9, N10 define and their programs pass `fully_typed`, then raise `MethodError` in the package's code; N11's program check overflows the stack; N12 defines; N13, N14 refused (the intersection read at its box) | `../ftt2/logs/corpus-review.log`, `../ftt2/logs/corpus-review-2.log` (on this branch) |
| julia `ftt2` decdc142f0, TraitWorld `ftt2` 9931561 (FT-T2 after its review: H1, H3; H4 as T-200) | **98 of 103**: N9 to N11 refused by the program's check (the kept-form binding), N12 refused at its package; X14, Y6, Z9, N13, N14 the expected failures of traits T-193, compiler C-184, traits T-195, T-200 | `../ftt2/logs/check-r3.log` |
| julia `ftt2` decdc142f0 (merged as `next` 311b2950c3), TraitWorld `ftt2` 9396f54 (the check's closures compiled once) | **98 of 103**, the same | `../ftt2/logs/check-r4.log` |
