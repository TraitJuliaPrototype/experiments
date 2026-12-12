# FT-S2: what an unbounded variable may call, `Equatable`, the members a build asserts (W-192)

Stage FT-S2 of W-192: item (2) of the order of [the Fable review of 2026-12-11](../../../writeup/reviews/2026-12-11-fully-typed-fable.md)
§5 (the user accepted it in full, 2026-12-12, so its recommendations are the decisions): finding 6 and action 3 (what an
unbounded `where` variable may call), finding 7 and action 4 (`Equatable`'s check signature and its members, T-188), §4
(a closed build names every member by use whose result it cannot show within an operation's declaration), and the
positive gates. By one Opus agent; no further agent.

**Status: merged** after [the Opus review of FT-S2](../../../writeup/reviews/2026-12-12-fts2.md) (merge after changes)
and the main session's decisions on it, applied (§ "After the review" below): julia `next` 60bfafe97e, TraitWorld
`unified` 3e28b1c, the experiments branch `fts2` into `main`. The rule text is in the references; the sections below
the review's describe the stage as first built and reviewed.

| Repository | Branch | Head | Worktree |
|---|---|---|---|
| julia | `fts2` (base `next` f961bb34bd) | 0aaa0e079c | `wt/fts2-julia` |
| TraitWorld | `fts2` (base `unified` d0428e1) | b4c2f37 | `wt/fts2-tw` |
| experiments | `fts2` (base `main` 5d3a161) | this commit | `wt/fts2-root/experiments` (a root of its own for `run_all.sh`) |
| writeup | `fts2-writeup` | 1134824 (E-579 registered) | `wt/fts2-writeup` |
| TraitDifferentialEquations | `fts2`, unchanged but for its manifest (the library at `wt/fts2-tw`, not committed) | 21a5aa5 | `wt/fts2-tde` |

## After the review

[The review](../../../writeup/reviews/2026-12-12-fts2.md) found item 1 admitted too widely (U1, U2), the box's equality
family opened one function at a time (U3), and a plain pirate of `==` reported nowhere (U4). The main session decided
(2026-12-12); each is built on the stage's branches:

| Decision | Built | Where | Rows, gates |
|---|---|---|---|
| U1, choice 2 rejected: **a branch needs a `Bool`** | a branch (`if`, `while`, `&&`, `\|\|`, `?:`) whose condition is typed by a set with a member that is no `Bool` is a fault in the module's own code: "a branch needs a `Bool`: … Bound the variable by `Base.Equatable`, or compare with `isequal`" | `TraitWorld/src/standin.jl`, `_bool_condition!` | Y1, Y2 refused; n82 (`F6N`) |
| U2: **a declared call at an open value needs a method at the stand-in** | where no method takes the call at the stand-in, a fault ("has no method at the open value: its declaration types the result, no method covers the variable") | `_walk_one_call!` | Y3, Y4 refused; n82; n86 lists Base's partial declarations: `isless`, `ndims`, `sprint`, and `show`'s `MIME` form |
| U3: **`Equatable`'s box forwards `isequal` and `hash`** with `==` | `isequal` at either argument and at both, `hash` of one and of two arguments, each asserting its declared result | `base/declared.jl` | Y5; gate n100 (new): every set whose kept forms forward one of the three forwards all, for sample members |
| Choice 6: **one declaration** | `Equatable`'s operation for the compiler is read from `==`'s declared signature that names the set, the entries the library's membership check reads | `base/declared.jl` | n86 |
| Choice 8: **counted as warnings** | the summary line counts the asserted members as warnings and names them: "Trim verify finished with 0 errors, 2 warnings (2 asserted results)." | `Compiler/src/verifytrim.jl` | n99 |
| Choice 10: **n99 links and runs** | `wide.jl` on its asserted branch exits 0; `wide2.jl` raises the assertion's `TypeError`, where the session returns `n = 1 :: UInt64` | gate n99 | n99 |
| U4: **a pirate's result judged** | a plain module's method that only the owner may define is judged against the declaration too, and a disjoint one reported where its author sees it; the build's refusal at a call it resolves by concrete types is not built: compiler C-184 | `TraitWorld/src/declared.jl`, `_declared_cheap` | Y6, C-184's expected failure |
| Proposals 1 to 3 | not built; open issues §3 | | |

**GT-41, U1's cost to the ports** (E-580; `gt39.sh r3 fts2`, the check of `TableCore` and `ODECore` in warn mode, julia
`fts2` 5df30f4820, TraitWorld `fts2` 3e28b1c, csp14c01, load 105 of 128): **0 entries newly refused** in either core.
`TableCore` 3 of 21 and `ODECore` 55 of 128 not fully typed, the same entries as on the current heads; no fault "a branch
needs a `Bool`" or "has no method at the open value" in either report (`logs/gt39-*-fts2-r3.txt`). The cores do not
branch on `==` at an unbounded variable: their comparisons are at concrete or bounded types. The forks' and the other
demonstrators' modules are in no fully typed mode, so the count waits for FT-7.

**What the review's changes broke:** gate n82's `counteq` (a branch on `==` at an unbounded variable) is refused, as
decided: moved to a module of its own that the gate expects refused; gate n86's partial declarations include `show`'s
`MIME` form, which the review's list did not name; the first forwarders of `isequal` and `hash` read `Any` in plain
inference (n86) and missed `hash` of one argument (n100): each forwarder asserts its declared result, and `hash` of one
argument is forwarded.

**Results after the review** (compute nodes, QoS standby; julia `fts2` 60bfafe97e (build b7, 2 more builds: b6
5df30f4820), TraitWorld `fts2` 3e28b1c):

| Run | What | Result | Log |
|---|---|---|---|
| r1, r2 | the corpus; n82 to n89, n97, n99, n100 | 48 of 50 (X14, Y6 expected); n82 (`counteq`), n86 (the forwarders, then `show`) and n100 (`hash` of one argument) failed, then pass | `logs/check-r1.log`, `-r2.log` |
| r3 | the corpus (50 rows); the library's 26 files | **48 of 50, X14 and Y6 the expected failures of T-193 and C-184; 26 of 26** | `logs/check-r3.log` |
| all4 | every gate | **136 of 136, stage gates 9 of 9** | `logs/gates-all4.log` |
| s4 | the ODE port's suite; the forks' session check; the four programs trimmed | **pass; pass; 0 errors each, each output (and PNG) the session's, no member asserted**; 4.6, 7.2, 6.8, 6.5 MB | `logs/suites-s4.log` |
| m1, m2 | `julia-next` rebuilt at the merged head; the smoke check on the merged heads (`m-build.sh`) | m1: the build stopped, `julia-next/base/JuliaSyntax` (a link to its `deps/scratch`) missing; restored, m2: **built (514 s); the corpus 48 of 50, X14 and Y6 expected; n82, n86, n99, n100, n36 pass; 26 of 26** | `logs/build-m-m1.out`, `logs/merged-m2.log`, `logs/build-m-m2.out` |

## What each rule now does

### 1. What an unbounded variable may call (finding 6, reading (b); action 3)

- **A declared signature with an untyped argument takes a value of an unbounded variable.** The call has the declared
  result. The package check accepts it: `hash(v[1], h)`, `repr(v[1])`, `isequal(x, y)`, `x == y` (a `BoolLike`),
  `show(io, x)`, `print`, `println`, another package's `@declare tag(x)::String`, the module's own declared function, and
  a declared result that names the variable (`keepv(x::T)::T`), each at `v::Vector{T}` with `T` unbounded (probes V1 to
  V8, corpus rows F6A, F6B).
- **How:** the inliner emits a declared function's call at an open value as the dynamic call and
  `Core._declared_result(call, T, f, args…)`, which checks its result. In a package's check (`ClosedCheck.package`) the
  check is flagged as the dynamic call already was (`IR_FLAG_OPEN_SET`): a program's build resolves both at each
  instance. The verifier took the flagged inner call as resolved and refused the outer one ("unresolved call:
  `_declared_result`"); it now takes both (`Compiler/src/ssair/inlining.jl`, `handle_declared_result!`).
- **The same rule at an operation's call** (found on the way, item 2): in a package's check an operation's call that the
  check does not split, or that has no case, or a split's call past its candidates, is one a program's build branches
  over the members it has. It was resolved only where the set had no member yet. A set with members that a check cannot
  list (`Equatable`, whose members include the families `Rational{S}` and `Complex{S}` and its kept forms) refused its
  operation's call at a box's object. Flagged at the three places such a call is made (`abstractinterpretation.jl`
  where `operation_split_type` gives no split; `inlining.jl`, `handle_call!` where the split has no case, and the
  split's fall-through call).
- **Rule 18: the program answers for an instantiation at a type that is no declared type.** At a concrete instance
  (`Int`, `String`, the program's own type) the program's check passes, as the package check did (rows F6A, F6B; gate
  n84's `ProgE`, `ProgF`). At `Any` (`digest(Any[1, args])`) the build cannot resolve `hash(::Any, ::Any)` inside the
  package's code. `fully_typed` now names such a refusal at the program's line, kind `:instance`, with the cause "the
  program puts `Any` for `T` of `digest(v::Vector{T}) where T` (Gen), no declared type (rule 6): the program answers for
  the calls at it (rule 18)", and the build's refusal below it as the next cause. The same for a "no method" below such an
  instance: refused at the program's line (`TraitWorld/src/fullytyped.jl`, `_rule18_site`, `_undeclared_binding`).
  - Only the direct instantiation counts: the first frame of the program's own code, and the frame just below it a
    method of a module in a fully typed mode, outside the program, whose instance binds a `where` variable or an untyped
    argument to a type that is no declared type (`is_declared_type`). A package that itself instantiates at `Any`
    answers itself.

### 2. `Equatable` (finding 7, action 4; the user's decision of 2026-12-12, traits §10.4)

- **The members** (`base/declared.jl`): `Bool`, Base's fixed-width integers (`BitInteger`) and floats (`IEEEFloat`),
  `BigInt`, `BigFloat`, `Rational{S} where S <: Union{Bool, BitInteger, BigInt}`, `Complex{S}` of those and of the
  rationals, `Char`, `String`, `SubString{String}`, `Symbol`, `Nothing`. No open abstract type: `Number`, `Real`,
  `Integer`, `AbstractString`, `AbstractChar` are not members, nor `Irrational{:π}`, `Missing`, `Vector{Int}` (probe EQ;
  gate n86).
- **A package's type joins by `@implement Base.Equatable T`,** checked as before against `==`'s declared signature at two
  members (`MoneyEq` defines; row F7B: a `Num` whose `==` returns an expression is refused, "outside Bool").
- **Its check signature:** a variable bounded by `Equatable` is checked at its box `Dynamic{Equatable}`, as at any
  trait's (`countsame(::Vector{Dynamic{Equatable}}, ::Dynamic{Equatable})`; it was "no check signature"):
  - the kept forms are members (`Dynamic{Z}`, `Compiled{Z}` where `Z <: Equatable`), as `@trait` makes them (lowering
    §2);
  - `==` at a kept form opens it to its object, at either argument and at both, so a box compares as the value it holds
    (`Dynamic{Equatable}(1) == Dynamic{Equatable}(1.0)`, `1 == box`, `box == 1`); with a value that is no member it is
    Base's fallback (`box == missing` is `missing` by Base's method at `Missing`): outside the contract (traits §7.4);
  - `Equatable`'s operation for the compiler (`jl_set_contract_operations`): `==` at two members, `Bool`, the declared
    signature that is its contract, so `==` at a box's object is a `Bool` in every code, as `IntegerLike`'s operations
    are. Its contract as the library's data stays none: `@implement Base.Equatable T` keeps its own check.
- **A `Num <: Real` whose `==` returns an expression** is accepted where it bounds itself out of `Equatable` (the default
  now) and declares its `BoolLike` result (`@implement Base.BoolLike Num` and the lifted `!`, `&`, `|`): row F7A. Without
  the `BoolLike` membership its `==` is refused, "returns Num, outside BoolLike" (probe NUM, `SymBad`).

### 3. The closed build names every member it asserts (§4)

- **A member by use whose method's result the build cannot show within an operation's declared result** is asserted at
  its branch by `Core._declared_wider(r, T, call)` (`base/boot.jl`; it returns `r` or raises the assertion's
  `TypeError`), where it was a bare `typeassert`. The verifier names each one (`DeclaredWider`), never refuses it, and
  every build, plain or a program's, prints them under one heading, apart from the counts of errors and warnings:
  ```
  Trim verify asserted 2 results of members by use that the build cannot show within an operation's declared result:
    a member's result asserted: `write(::Wide, ::UInt8)` returns Any, which the build cannot show within Int64, the declared result of `write(::IO, ::UInt8)::Int64` (where it returns outside it, the binary raises `TypeError` and a session returns the value: compiler §7.6)
  ```
  With `JULIA_CLOSED_BUILD_REPORT` each comes with its stack (`Asserted #k:`). A disjoint member stays as it was:
  refused where the program asks, a warning in a plain build (gate n99's `odd.jl`).
- **The build's check in a session** lists them too: `fully_typed`'s report has `asserted` and prints it (gate n89's
  `ProgWide`).
- **Operations only:** a `Callable{A, S}`'s result keeps its own check (`_callable_result`).
- None of the four demonstrators' programs has such a member: their builds print no heading.

### 4. The positive gates

- **n82** (the stand-in): a module in `@enforce_fully_typed` whose generic methods compare (`==` at `Equatable`'s box,
  `==` and `isequal` unbounded), hash, print and `repr` a value of their variable, and call another package's declared
  function, the module's own, and one whose result names the variable, passes its package check;
  `countsame`'s check signature is the box.
- **n84** (composing): the generic package `Gen` and three programs: at `Int` and `String` (`ProgE`), at the program's
  own type joined to `Equatable` (`ProgF`), at `Any` (`ProgG`: refused, each site the program's line with rule 18's
  cause).
- **n86:** `Equatable`'s members and its box; the list loses `==(::AnnotatedString, ::AnnotatedString)` (no longer at
  `Equatable`'s signature).
- **n89:** `ProgWide`, the asserted member in the session's report.
- **n99** (new): a plain trimmed build of `prog/wide.jl` names the asserted members; of `prog/odd.jl` names the disjoint
  member and asserts none.
- **The corpus:** rows F6A, F6B, F7A (no false refusal) and F7B (refuse). On the current heads F6A, F6B, F7A fail
  (refused, "unresolved call: `_declared_result`"; `Num` refused at `Equatable`'s `Bool`) and F7B passes: the rows
  discriminate (`../must-refuse/logs/run-heads-r4.log`).

## What the `Equatable` change broke, and how it was fixed

| Where | What broke | The fix, by the design |
|---|---|---|
| Base's build | nothing | |
| gate n86 | `==(::AnnotatedString, ::AnnotatedString)` no longer meets `==`'s `Equatable` signature: its listed verdict was stale | the list line dropped |
| gate n86 | the kept forms' `==` read `Any` in plain inference (the object's `==` at `Equatable` is plain code) | `Equatable`'s operation for the compiler: its contract is the declared signature, so the call is a `Bool` in every code, as `IntegerLike`'s |
| gates n82, n84, row F6A | with the operation, the package check refused `==` at the box's object: an operation's call at a set with members it does not split was unresolved | the package check's rule for an operation's call at a set with no member yet, applied to every operation's call it leaves to dispatch (item 1, third bullet) |
| the library's test `core.jl` | it counted all memberships on `Int8`'s TypeName (`Equatable`'s entry is on it now, where it was on `Number`'s) | counted by set |
| the library's test `operations.jl` | a comment ("a number is a member") | "a float is a member" |
| the ODE port, the forks, TraitTables, TraitMakie, TraitCSV, TraitReport | nothing: no port names `Equatable`, and no port's module is in a fully typed mode | |
| the four trimmed programs | nothing: 0 errors, outputs (and PNGs) the session's, no asserted member | |

## Results

Compute nodes, QoS standby. Build times: b1 918 s, b2 525 s, b3 858 s, b4 870 s, b5 869 s (`logs/build-b*.out`).

| Run | Build | What | Result | Log |
|---|---|---|---|---|
| p1, p2 | 6ff0b9bd2c, library d0428e1, b4c2f37 | the probes | V1 to V8 define; `Equatable`'s members and box as above; `Sym` defines, `SymBad` refused; `GenP`'s programs at `Int`, `String` fully typed, at `Any` refused (p2: at the program's line) | `logs/probes-p1.log`, `-p2.log` |
| c1 | 6ff0b9bd2c, b4c2f37 | the corpus; the library's 26 files; n82 to n99, n36 | 42 of 43, X14 T-193's expected failure; 25 of 26 (`core.jl`); n86 failed (above) | `logs/check-c1.log` |
| all1 | 6ff0b9bd2c | every gate | 132 of 134 (n72: its environment missing in the gates' worktree, copied in; n86), stage gates 9 of 9 | `logs/gates-all1.log` |
| s1 | 6ff0b9bd2c | the ODE port's suite; the forks' session check; the four programs trimmed | pass; pass; 0 errors each, each output (and PNG) the session's; 4.6, 7.2, 6.8, 6.5 MB | `logs/suites-s1.log` |
| c2, c3 | 6ff0b9bd2c | n82, n84, n89, n99 | n89 and n99 written against a stream that forwards (no member asserted: the build types the forward by the declaration), rewritten with `Wide`; then pass | `logs/check-c2.log`, `-c3.log` |
| all2, s2 | 30f840bda1 (the operation) | every gate; the suites | 133 of 135 (n82, n84: the operation's call at the box), stage gates 9 of 9; suites pass, 0 errors each | `logs/gates-all2.log`, `logs/suites-s2.log` |
| c5, c6 | af66bc7a6b, 371fa00d9e | the corpus, n82 to n84 | F6A, n82, n84 still refused: the call was the split with no case (diagnosed, `diag_eq2.jl`) | `logs/check-c5.log`, `-c6.log` |
| c7 | **0aaa0e079c** (the stage's head) | the corpus; n82 to n84 | **42 of 43, X14 T-193's expected failure**; F6A, F6B, F7A, F7B pass; 3 of 3 | `logs/check-c7.log` |
| all3 | 0aaa0e079c | every gate | **135 of 135, stage gates 9 of 9** | `logs/gates-all3.log` |
| c8 | 0aaa0e079c | the library's 26 files | **26 of 26** | `logs/check-c8.log` |
| s3 | 0aaa0e079c | the ODE port's suite; the forks' session check; the four programs trimmed | **pass; pass; 0 errors each, each output (and PNG) the session's, no member asserted**; 4.6, 7.2, 6.8, 6.5 MB | `logs/suites-s3.log`, `logs/build/` |
| p4 | 0aaa0e079c | the probes | as p2; V5's check signature the box | `logs/probes-p4.log` |

## Costs (E-579)

E-579 (the registry's row on branch `fts2-writeup`): a package's precompile with and without the check, as E-578; both
settings in one job on one compute node (csp14c02, load 84 to 87 of 128), two runs each, 4 cores. The control is the
current heads (julia `next` f961bb34bd, TraitWorld `unified` d0428e1).

| Setting | `TableCore` without / with | `ODECore` without / with | Entries not fully typed (warn mode) | Narrowed branches | Image with the check | Log |
|---|---|---|---|---|---|---|
| heads (control) | 3.7, 3.7 / 12.7, 12.3 s | 6.8, 6.9 / 93.1, 93.2 s | `TableCore` 3 of 21, `ODECore` 55 of 128 | 6, 152 | 2.30, 7.22 MB | `logs/gt39-*-heads-r2.txt` |
| **fts2** | 3.6, 3.6 / **12.2, 11.8 s** | 6.6, 6.8 / **89.3, 92.7 s** | the same | 6, 152 | 2.30, 7.22 MB | `logs/gt39-*-fts2-r2.txt` |

- **The stage costs nothing measurable:** the check's factor is ×3.3 (`TableCore`) and ×13.5 (`ODECore`) on the stage,
  ×3.4 and ×13.6 on the control, within the runs' spread. Neither package calls a declared function at an unbounded
  variable nor compares at `Equatable`, so the walk reads the same 8,942 readings.
- **The ports' verdicts do not change:** the same entries are not fully typed, for the same faults.
- A first run (r1) measured the library of `wt/ft1-tw` in both settings (`gt39.sh` replaced the library's path in the
  manifests by a path under the stage's root, which matched nothing); its logs were dropped, and the script names the
  workspace's real paths.

## The choices

Each is mine, made while building; each waits for the review.
1. **`Core._declared_result` resolved by the flag the dynamic call has** (`IR_FLAG_OPEN_SET` on the check statement in a
   package's check), not by a new mechanism: the call and its check are one declared call. A program's build is
   unchanged: at a concrete instance the call resolves by its types and no `_declared_result` is made.
2. **`==` at an unbounded variable passes, typed `BoolLike`; a branch on it is accepted.** At a non-`Bool` value `if`
   raises `TypeError` as in Julia; that is no "no method" (rule 15). Code that wants a `Bool` bounds its variable by
   `Equatable`. (V7.)
3. **Rule 18 attributed by the library's report** (`fully_typed`), at the direct instantiation only. The trimmed build's
   verifier still prints the refusal at the package's statement, with a stack whose program frame is the line the report
   names (proposal 3).
4. **`Equatable`'s members enumerated** from §10.4's list, the closed families as `Union`-bounded families. No other
   type of Base's (`Irrational`, `VersionNumber`, `UUID`, the dates of a standard library) is added.
5. **`Equatable`'s box as `IntegerLike`'s**: the kept forms' memberships in Base's image, `==` at a kept form at either
   argument and at both (three methods per pair of forms, so no call at two boxes is ambiguous), marked `no_forwarder`,
   `kept_forwarding`. A box against a value that is no member takes Base's other methods.
6. **`Equatable`'s operation for the compiler** (`jl_set_contract_operations`, `==` at two members, `Bool`), so that the
   kept forms' `==` reads `Bool` in plain code too, rather than listing them in gate n86 as wider. The library's contract
   data stays none, so `_is_declared_set(Equatable)` holds and `@implement Base.Equatable T` keeps its check.
7. **An operation's call left to dispatch in a package's check is resolved** wherever the check leaves it (no split, no
   case, past the candidates), not only at a set with no member yet: the set gains members in the programs that use the
   package, which compiler §7.6 already says of the package check. Three sites, one rule.
8. **The asserted members are named under their own heading,** not as warnings in the verifier's count: a program's
   "0 errors" and the demonstrators' scripts (which count `Error #` lines, warnings among them) keep their meaning. The
   heading is warn-coloured and printed by every build.
9. **Gate n89's `ProgFwd` stays as it was** (no member asserted there: in a build the forward's own call at the field
   typed `IO` has the declared result); the asserted case is `ProgWide`, a stream whose `write` reads `Any`.
10. **Gates n82 and n84 extended**, n99 new for the trimmed build's output (n89 holds the session's side).

## Proposals (a rule beyond what the reviews say; not decided)

1. **An exported parametric struct's typed default constructor as a declared signature** (the FT-S1 review's §5
   observation, sent to this item with finding 6). `Box17(x)` and `Box17{T}(x)` at an unbounded `T` are refused by rule
   14 ("whose result is not declared in terms of it"), though rule 8 says the struct's definition declares its typed
   default constructor. The call cannot simply be settled: another package may add `(::Type{Box17{Mine}})(x::Mine) = 1`
   (no piracy: `Mine` is its own), so a declared constructor needs entries on the type's constructors and rule 10 for
   other packages' constructor methods. A constructor's declared signatures have no home today (a constructor is a
   method of `Type{Box17}`, whose TypeName is `Type`'s). Proposal: declare them on the struct's own TypeName (`Box17`'s
   `declared`), read by the boundary pass and the definition hook for a method of `Type{<:Box17}`. Not built.
2. **`Base.BoolLike` gets a check signature the same way** (its kept forms and their `!`, `&`, `|`): a variable bounded
   by `BoolLike` is today "no check signature", as `Equatable` was. Not asked by the review; not built.
3. **Rule 18 in the trimmed build's verifier too:** the attribution is the library's (the session's check); a build's
   verifier lists the refusal at the package's statement with its stack. Naming the program's frame there needs the
   verifier to know the declared types (rule 6), which are the library's today.

## The rule text for the merge

- Traits §14.3, the boundary pass: "an operation or a declared function, each combination of its argument types within
  one declared signature; a declared signature with an untyped argument takes a value of an unbounded variable, and its
  call has the declared result"; an operation's call the check leaves to dispatch is resolved (compiler §2.7).
- The design note: rule 7's sentence on `hash` at `Dict{K, V}` goes; rules 14 and 22 in the same words as §14.3; rule
  18: "a program that puts a type that is no declared type (rule 6) for a package's variable answers for the calls at
  it, named at the program's line"; the lemma's limit "instantiation at declared types only (finding 6 (b), open)"
  becomes the third lemma as decided.
- Traits §10.4: a variable bounded by `Equatable` is checked at its box; its kept forms and their `==`; its operation for
  the compiler. T-188 retired.
- Compiler §7.6: "A member by use whose method's result the build cannot show within an operation's declared result is
  named in the build's report, with the method and the declaration, whether the build refuses it (disjoint) or asserts
  it (wider). A plain build prints it as a warning."
- Julia change rows from 292: the declared call's check resolved in a package's check; `Equatable`'s members, kept forms
  and operation; `Core._declared_wider` and the verifier's heading; an operation's call left to dispatch resolved in a
  package's check.

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`. The scripts resolve
the root as `wt/fts2-root`, which links every directory of the workspace (and `wt`) but `experiments`.

| Script | What |
|---|---|
| `build.sh <label>` | build `wt/fts2-julia` (`tools-local/build.sh`), log `logs/build-<label>.out` |
| `probe.sh <label> [V EQ NUM PROG]`, `probes.jl` | the probes: finding 6's cases, `Equatable`'s members and box, a `Num <: Real`, a generic package's programs |
| `check.sh <label> [corpus] [lib] [gate patterns…]` | the corpus (`-v`), the library's 26 files, the given gates, on the stage's trees |
| `gates.sh <label> [pattern…]` | every gate (no pattern) with the stage's gates (`TW_ROOT=wt/fts2-root`) |
| `suites.sh <label> [tde forks mbuilds]`, `m-builds.sh` | the ODE port's suite (`wt/fts2-tde`), the forks' session check (`env-forks`), the four programs trimmed (`env-demo`) |
| `gt39.sh <tag> [heads\|fts2…]`, `gt39.jl` | E-579: the package check's precompile cost, `TableCore` and `ODECore`, against the current heads |
| `m-build.sh <label>` | build `julia-next` at the merged head, then the smoke check on the merged heads |
| `diag_eq.jl`, `diag_eq2.jl` | the diagnoses: `==` at `Equatable`'s box in a package check; the closed check's IR of the kept forms' `==` with each statement's flags |
| `prog/wide.jl`, `prog/odd.jl` | gate n99's programs |
