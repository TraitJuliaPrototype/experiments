# ode: the ODE library's core through the package check, whole (E-987)

`ODECore` is the core of TraitDifferentialEquations: problems, callbacks, integrators, solutions, Tsit5. It was written for speed, not for the check. This stage brings it through the package check whole, and lists where the check's rules are weak on it. The plan: `writeup/plans/2026-12-24-one-session.md`, order 5.

**Base:** julia fcec20aeef (`wt/rec-julia`, not changed here), TraitWorld f665c26, TraitDifferentialEquations 3618806, the other ports at the merged heads. `ARM=base` in `common.sh`.

# What decides, written before the first run of a changed port

*Nothing in this section is changed after the first run on a changed port.*

"Engine on" is the bounds check compiled in (the library's preference `bounds_engine`). "Engine off" is what a user has by default.

1. **Entries.** 103 of 169 pass at the base (`logs/path-base.log`). The aim: every entry but those that need a change of Base or of the design. Every one that does not pass is named with its owner. An entry taken out of the checked surface counts as missed. If the port's changes change the number of entries, both numbers are given, and an entry of the base that is gone is named.
2. **The solver stays as fast.** Engine off, stage against base by turns, at least 5 runs each, medians (`time.sh`):
   - Lorenz (n = 3, 0 to 100) by a plain function and by a problem type; a diffusion chain (n = 1000, 0 to 100); a stiff system by Rodas5 (Robertson's); the gradient of a loss through a solve by ForwardDiff; Lorenz with a discrete and a continuous callback. Each: at most 3 % slower, allocations not higher.
   - The first solve in a fresh process, and the load: at most 5 % slower.
3. **The public API is unchanged.** The port's tests pass with the engine off and on, unchanged but for what they say of a changed internal.
4. **A repaired rule accepts nothing wrong.**
   - The must-refuse corpus as at the base.
   - Gate n293's compositions (packages A and B and a user, both orders), extended by a case for each repaired rule.
   - The twins and random programs that earlier stages used on the check: no wrong program accepted that the base refuses, no right one lost.
   - A verdict that passes and then raises is a fault of this stage, repaired before the hand-in.
   - Each repaired rule has a gate that fails on the base, and in it a case that must still be refused.
5. **Stage comp's five packages:** the verdicts of `../rec/logs/comp`.
6. **The time of ODECore's first package check in a session:** the base is 18.7 s in `logs/path-base.log`, about 17.5 s on a quiet node. At most 10 % more, by turns; a larger number is given with its cause. (More of the module is read once it is no longer refused at its first call.)
7. **Ordinary code.** A line that is there only for the check is counted and named. An `@assume` is allowed only for code of a package that declares nothing; each is listed and tested.

# The entries that do not pass at the base, by the rule that stops each

Written before any repair. "First" is the first cause in the entry's own code; many have more behind it (`faults.py logs/path-base.log`).

| Owner | Entries | Where | What stops them first |
|---|---|---|---|
| port | 12 | `DiscreteCallback`, `ContinuousCallback`, `VectorContinuousCallback`, with and without keywords | an untyped argument stored in a field typed `Callable` (671) |
| port | 12 | `ODEProblem` (6), `remake` (6) | untyped `u0`, `tspan`, `callback`; the state's type chosen by dispatch on ForwardDiff's `Dual`; the kept function's type computed from the state's |
| port | 5 | `step_interp!`, `advance!`, `interpolate`, `solve_core`, `init_core` | arithmetic at a state's element type `T` with no bound |
| port | 5 | `enter_callbacks`, `enter_callbacks!` (3), `adapt_callbacks` | "callbacks in any form": an untyped argument that most types do not fit |
| port | 4 | `solve_ode` (2), `init_ode` (2) | an untyped problem |
| port | 4 | `Newton(; linsolve, maxiters, tol)` | untyped keywords |
| port | 3 | `ODEFunction` | a function's properties read by reflection (`hasproperty`), an untyped mass matrix |
| port | 3 | `at` of a solution, `sol[i, :]`, `sol.ps[:x]` | functions of TraitArrayTools and TraitIndexing that declare no result |
| port | 2 | `newton_stage!`, `nlstage!` | a problem of any element type given to code at `Float64` |
| port | 2 | `step!(integ, dt)` | `T(dt)` at a time type `T` with no bound |
| check | 8 | `jacobian!`, `rhs_function`, `system`, `mass_matrix`, `jac_prototype`, `problem_callbacks`, `core_problem`, `nlcache` | no check signature: a variable whose bound only the struct states (781) |
| check | 2 | the defaults of `jacobian!`, `event_affect_neg!` | a trait's default is read at arguments of any type, not at those the trait declares |
| check | 2 | `step!(integ)`, `core_problem` at the trait | a declared field of a box, read at a name that is not constant |
| check | 1 | `sol[:x]` | an operation of another package's trait at the module's own member |
| check | 1 | `enter_callbacks!` of callbacks entered at other types | a method's variables fixed by another argument |



# The result

**Built:** TraitWorld 4dedaf4, TraitDifferentialEquations ee63f2c, julia fcec20aeef (not changed). Branches `ode` of the library, the port and the experiments.

A log's first line names its heads. The path test, comp, the twins, the cases, the times and the oracles are at these heads. The port's own test logs, `gates-*.log` and `path-stage-modes.log` were made with TraitWorld 8d58552. What came after it in the library is a refactoring, and questions noted or asked in another form so that kept verdicts hold in another session.

## The criteria

| Criterion | Verdict | Numbers |
|---|---|---|
| 1. Entries | **missed by one entry** at the merge | 170 of 173 as the trees stand; 172 of 173 with TraitArrayTools' mode line. The one left needs TraitIndexing's getters typed, or the design (below) |
| 2. The solver stays as fast | **met in time for all six cases; missed in allocations by 32 B and 96 B in two** | the table below |
| 2. First solve and load | **missed** | first solve 20.7 to 54.2 ms (+162 %). Load: medians 632 to 651 ms (+2.9 %) on a noisy node, least 552 to 619 ms (+12 %); the set before it, in the history of `logs/time.log` (4ba86857), has medians 552 to 612 ms (+10.8 %). Read as missed |
| 3. Public API, the port's tests | met | pass with the engine off and on (`logs/tests-stage-{off,on}.log`); three groups of tests added |
| 4. Repaired rules accept nothing wrong | met | corpus as at the base, 366 of 484 rows (`../oracle-runs/ode`); n293 OK (101 programs); twins: two answers better, none worse; each rule's gate fails on the base (`logs/gates-base.log`) |
| 5. comp's five packages | met; one module reads better | `logs/comp`: TextTables 47 of 49 pass, the reference 46 of 52. Three of its entries only forwarded for a tie and are none now. The other modules' verdicts, the order of loads, late packages, tests and trimmed builds as the reference; one more entry builds ahead (`ahead.log`) |
| 6. The time of the first check | **missed** | 18.7 to 58.7 s, medians of 3 by turns on a loaded node, the stage's runs 48 to 67 s (`logs/checktime.log`); 18.7 to 36.5 s in single runs on quieter nodes (`logs/path-base.log`, `logs/path-stage.log`) |
| 7. Lines only for the check, assumptions | one place, two `@assume`s | below |

Speed, engine off, 9 runs each by turns, medians (`logs/time.log`, node load 70 to 90 of 128):

| Case | base | stage | change | bytes |
|---|---|---|---|---|
| Lorenz, a function | 734.9 µs | 733.3 µs | −0.2 % | same |
| Lorenz, a problem type | 570.5 µs | 576.1 µs | +1.0 % | +96 of 1.27 MB |
| diffusion chain, n = 1000 | 2092 µs | 1972 µs | −5.7 % | same |
| Robertson, Rodas5 | 109.1 µs | 110.0 µs | +0.8 % | same |
| gradient by ForwardDiff | 42.4 µs | 40.5 µs | −4.7 % | +32 of 18.4 kB |
| Lorenz with callbacks | 1307.2 µs | 1313.5 µs | +0.5 % | same |

**Why three numbers miss:**
- **The first solve.** Code of ODECore's constructor in its image is lost at ODECore's own load, by two faults of the compiler's record of memberships. No later package ends it. Section "The first solve"; findings 941, 942.
- **The load.** 60 ms more. About 20 ms are ForwardDiff's new extension; the rest is more methods and memberships. (Another 60 ms were the library's own, compiled again at each load; that is repaired.)
- **The check.** The module is read whole now. The base stops at the first untyped line of 66 entries, and what lies behind it is read for the first time. The number of calls read at stand-ins goes up about four times (samples in a profile, 1,425 to 5,577), all rules in proportion. About a quarter is Julia compiling the engine's own closures; 6 % is naming stand-ins, which a name kept for each type would save.

## The first solve

**No later load ends ODECore's code. It is lost at ODECore's own load.** An earlier version of this file said that TraitNonlinearSolve's declarations end it. That was a guess, and it is wrong.

What was run: `ended.sh`, engine off, a fresh process each. Arms: the base, the stage, and `cell`, a copy of the stage's port with two more arguments on one constructor of TraitArrayTools (`probes/cell/port.patch`). The copy measures the cause's share; it is no proposal.

**What is lost** (`logs/ended-<arm>.log`; packages loaded one by one):

| | base | stage | `cell` |
|---|---|---|---|
| instances of the port's methods lost at ODECore's own load | 1 | 12 | 0 |
| lost at TraitNonlinearSolve's own load | 0 | 1 | 0 |
| ended by any load after ODECore's | 0 | 0 | 0 |

- Three of the twelve recorded a membership question: `_partial`, `_entered` at a wrapper, `_core_jacobian` at a wrapper. The other nine rest on them: `_boxed`, `_entered`, `_problem_of`, `ODEProblem`.
- All three recorded the same: `implements(Type{X}, Type{S}) where {X <: Callable, S}`, with no method. It says "every membership of `Callable`". The load finds 11, all of them there when the code was compiled.
- The umbrella's image holds a copy of the same code and loses it in the same way (the log of its validation). So open issue 228 is not the reason.
- The base's one lost instance is the same fault at `IntegerLike` (`VectorContinuousCallback`).

**What it costs** (`logs/first-times.log`, medians of 9 by turns; `logs/first-<arm>.log`, one run each with compile times):

| | base | stage | `cell` |
|---|---|---|---|
| `ODEProblem(lorenz!, …)` | 14.2 ms | 49.4 ms | 15.2 ms |
| `solve` | 9.2 ms | 9.1 ms | 8.8 ms |
| both | 23.4 ms | 58.5 ms | 23.9 ms |

- The lost code accounts for 34.6 of the 35.1 ms. The rest, 0.5 ms, is within the noise.
- By method: `_problem_of` 9.1 ms and `_entered` 4.2 ms are compiled again, and `ODEProblem(lorenz!, …)` takes 26.4 ms and not 8.0, for it infers them again. Together 31.7 ms, in a run where the problem took 32.3 ms longer than the base's.

**The rule.** Nobody asked "is this a `Callable`". The code calls `PartialFn(f, p)` at a `Callable` and a `Vector{Float64}`, and one method matches. The compiler records which methods the lookup *dropped* because an argument is no member of the set there, since a later membership could bring them back (compiler §4.8). Two faults meet:
- **941: a method that can never be called there is counted as dropped.** `DiffEqArray{E}(u::Vector{Vector{E}}, t::Vector{Float64}) where {E <: Interpolable}` has another callee. A difference in a position ends the matter only if neither type names a set (`ml_matches_dropped`, `src/gf.c`). This callee names one, in the bound of `E`, so it is passed over, though no membership makes it `PartialFn`. The argument `Vector{Vector{E}}` names a set too. The pair (`Vector{Vector{E}}`, `Callable`) is then widened to every type. `logs/cell.log` lists the methods.
- **942: "every membership" cannot be checked at a load.** The record means "none was added since". The image's validation reads it as "there is none" (`verify_absence`, `Compiler/src/reinfer.jl`). For a set with members it always fails.

It is about any code. `logs/cell.log` has the smallest case: `struct Rec{E <: Num}; u::Vector{E}; t::Vector{Float64}; end` in one package makes `g(f::Callable, p::Vector{Float64})` in another lose its image code. Without the bound it holds. With the four ports loaded, 13 of the 22 lost instances of the images are lost by this (`logs/every-stage.log`); at the base 1 of 10.

**Would a narrower question hold?** Yes.
- The right question here is none: the callees differ for good.
- Where the callee fits, the pair itself is enough: `Vector{Vector{E}}` in `Callable`. Only the owner of the type or of the trait may declare it, here Julia, so no later package ends it.
- The question asked now, over every type `S`, is one that any package may answer with its own callable struct. If only 942 were repaired, TraitNonlinearSolve's declarations would end the code.

**Proposal, in julia; the port stays as it is.** Its constructor is ordinary trait code, so to write it otherwise would be a patch at the case.
1. 941: in `ml_matches_dropped` a position with no common type ends the matter also where a type names a set, if no membership could make the two meet (`jl_could_join`, both ways). For all three methods counted here it answers no.
2. 941, second part: a member side that names a set is recorded as the pair and the absences of its own bound, not as every type.
3. 942: "every membership" is saved with the methods in force, as a call's edge is, so the load asks whether one was added.

The first alone should give back the 34.6 ms: the `cell` arm shows the time without the widened pair, but no julia with the repair was built. **What would show it wrong:**
- a method dropped by its callee, or by another position, that a membership does bring back, with old code still valid. The gates to ask: n223, n224, n229, n241, and a random test that declares a membership after the call is compiled and compares with a fresh session;
- a lookup that gets slower, since more positions are compared: the time to load and to infer;
- for 942, an image whose code misses a membership that another image added first: two packages loaded in both orders.

## The oracles

At the heads above, through this stage's root: `../oracle-runs/ode/summary.md`. Nothing fails that is not known.

| Oracle | Result |
|---|---|
| corpus | 366 of 484 rows, as the base; the other 118 are known |
| gates | 283 pass; n75 and n130 fail, both known |
| lib | 28 of 29 files; `declsigs.jl` is known |
| suites | the port's tests pass; the network port's failures as the base |
| mbuilds | table, report, plot, ode: 0 errors, output equal |
| base, scan, record | known only; 4 ambiguities, 2 sites and 782 lines (the base 794) |

Two gates' lists changed. n86 has five more `vacuous` rows of `convert`, in the class it describes: these variables stand under their struct's bound now. n170's list of allowed questions (`../ne8b/asks-allowed.txt`) has eight more. The mutants of `../decl/mutants.sh` were not run: the script writes into another stage's depot.

# The entries

`ODECore` has 173 entries now: the 169 of the base and four of the new operation `primal`. None of the base is gone (`entries.py`).

| Path test (`logs/path-*.log`) | base | stage, no mode line below ODECore | stage, TraitArrayTools with a mode line (`path-stage-modes`) |
|---|---|---|---|
| ODECore passes | 103 of 169 | 170 of 173 | 172 of 173 |
| ODECore refused, not yet | 25, 41 | 2, 1 | 0, 1 |
| TableCore | 22 of 26 | 22 of 26 | 22 of 26 |
| CSVCore | 16 of 18 | 16 of 18 | 16 of 18 |
| PlotCore | 95 of 108 | 95 of 108 | 95 of 108 |

What is left:

| Entry | Owner | What stops it | What it needs |
|---|---|---|---|
| `at(sol, τ)`, core.jl:1031 | port, module TraitArrayTools | calls `linear_at`, whose declaration counts only in a module with a mode line | the mode line; the module passes fully typed (`path-stage-modes`) |
| `sol[i, :]`, core.jl:1126 | port, module TraitArrayTools | the same with `component` | the same, and the rule on callable members below |
| `sol.ps[:x]`, core.jl:1114 | port, module TraitIndexing, and the design | `getparam` indexes a parameter object of which nothing is known (`_value(p, i)::Any = p[i]`) | TraitIndexing's getters are dynamic by design: 6 of its 16 entries are refused. A mode line there does not help ODECore: tried, ODECore falls to 151, because the declared getters then count and do not pass |

**At the merge:**
- `TraitArrayTools` gets a mode line, `TraitIndexing` none.
- Each manifest in use that lists TraitArrayTools needs its new extension: a `weakdeps` entry for ForwardDiff and `TraitArrayToolsForwardDiffExt`. The three of the oracles (`tools/oracles/env`), `../w134/env_demo`, `../w135/env_jll` and `../w156/env_demo` have it in this branch.
- With the mode lines ODECore is not whole: one entry is left.

# The rules repaired in the library

All in `src/bounds.jl`, but for what is said. Each has programs in a gate that fail on the base, and programs that must be refused beside them.

| Rule | It accepts now | It still refuses | Gate |
|---|---|---|---|
| 781: a variable takes the bound that its struct states | `f(x::S{T}) where T` at `struct S{T <: B}`; bare families; a bound that is a trait at open parameters, an intersection or another family (also `src/check.jl`) | an operation the bound does not state; two of an intersection's values added | n298 |
| the variables that a call's other argument fixes | a method's `U` at `Entered{U}` | a method that fixes none, or one of two | n298 |
| a value that may be a tuple; a struct's field beside one | each arm read | the elements asked for a sum | n298 |
| a box's declared field at the trait's open parameters | read and written at the declared type | a field not declared; a constant field written; another type written | n299 |
| a value read at the box of its trait is some member | tests of its type and the module's own methods below the trait: each arm is read | an arm that no method takes (it passed at the base) | n299 |
| a member of one trait tested against another, or asserted there, is a member of both | the other trait's operations and the module's functions at it | methods of two traits that tie there (it passed at the base, and raised) | n299, n301 |
| a trait's default is read at the types its operation declares | `T(x)` and arithmetic at the trait's parameters | arithmetic the trait does not state of `T` | n300 |
| an operation of another package's trait at the module's own member | the contract's result | its result taken for another | n301 |
| an operation whose result names the member beside another type, `Union{Self, Float64}` | the union, each part followed | the part that is not `Self` used as one (it passed at the base) | n301 |
| a kept function is held to its signature where it is called | a function in a field, a variable or a constructor's result, at its signature | a call at another type (it passed at the base) | n298, n301 |
| a store by its name, `x.f = v`, asks for that field's conversion | a struct with other fields that no value converts to | a value the field has no conversion for | n301 |
| a box's value is a member of `Callable`, and each of the box's signatures is read, one after the other | a callable struct boxed at two signatures (read as a recursion before) | a struct with a call method that does not declare `Callable` (it passed at the base, and raised) | n301 |
| a plain package's method of a Base operation that a trait states, outside the arguments the trait states (`src/implement.jl`) | `Base.:+(::Any, x::Own)` beside a trait's `+(a::X, b::Self)`: defined, where the base refused it or left it inactive at a load | a method that would run in place of the wrapper's forwarding | n301 |
| a joint method that forwards to the member is the two traits' machinery (`src/check.jl`) | `Base.:+(a::Dynamic{<:All{FloatLike, St}}, h::Float64) = unwrap(a) + h` | one that returns, calls or passes anything else | n301 |
| a member that is callable besides, given to another package's checked function at a trait | `component(sol, i)` | the same at a place that calls it | n301 |

What a program gains or loses by them, over the twins of the earlier reviews (`twins.sh`, `logs/tw-*`; 13 files on both libraries): two answers better, none worse. One wrong acceptance of the base is refused now (`DR:vec` of `hand2.jl`), one program that passed without a reason is `ok` (`D:callable` of `hand.jl`). The base's other wrong acceptances stay: they rest on Base's undeclared functions, which those tests count by design.

# The port

- **Number traits.** `StateNumber` states what the solvers do with a state's number: it meets `Float64`, and the result is its own or `Float64`. `WideNumber` is one that no `Float64` widens. `DualNumber` is one that carries derivatives. They take the place of dispatch on ForwardDiff's `Dual` and of arithmetic at an unbounded `T`.
- **22 joint methods,** 18 in ODECore and 4 in TraitArrayTools: `FloatLike` and `StateNumber` both state `+`, `-`, `*`, `/` with a `Float64`, so a number known by both needs a method for the tie (traits §6.3). They are the largest cost of the design here: finding 926.
- **An extension of TraitArrayTools for ForwardDiff** makes a `Dual` a member of its trait. The trait's owner declares it, so nobody is a pirate.
- **Callbacks** enter by a method of their trait (`_enter_member!`) and are kept by `_keep!`, one method for each kind.
- **The user's functions** are asserted at the signatures the solver calls them by, where they enter.
- **Two `@assume`s,** both for ForwardDiff, which declares nothing: `_dual` (makes a dual from a value and its partials) and `_partial` (reads one). The port's tests ask both at chunks 1 to 12.
- **A record holds a called value whose type declares nothing** (`Called`, frontend.jl): a model of a package without traits, such as NetworkDynamics' `Network`. Its call is known when it runs, as that of any function given. Without a record such a model declares `Callable`, as before.
- **The problem is made at known types:** the Jacobian's type is a type variable of the methods that pass it on, and the user's function is asserted in a method of its own type (`_partial`). Without the second a trimmed build could not name the function (finding 922).
- **Lines that are there only for the check: one place.** `Undeclared` in core.jl, a mutable holder (3 lines, one method, one call): it reads `mass_matrix` by reflection from a value whose type declares nothing. Without it the check follows the value's type. It is there because a wrong mass matrix must raise and not be ignored.
- A `T(x)` or a loop in place of `collect`, `copyto!` or `Vector{T}(x)` at a vector of an open type: in `_state` (two), the constructors of `DiffEqArray`, and `_floats`. They are plain code, and stand there because Base declares no result for these (below).

# Base's missing declarations

No failing entry of the base is stopped first by one: the port's own untyped code stands before it. Bringing the port through met six. The port writes a loop at each, so none is needed now. `basecalls.jl` asks each call as written, then with its result assumed.

| Call at an open vector | As written | With the result stated | Entries that would use it | Proposal |
|---|---|---|---|---|
| `Vector{T}(x::AbstractVector{T})`, `Vector{Float64}(x)` | not passing | passes | `ODEProblem`, `remake` by `_state`; `DiffEqArray` | declare `(::Type{Vector{T}})(::AbstractVector{S})::Vector{T}` where `convert(T, ::S)` is declared |
| `collect(x)` | not passing | passes | `_floats` of the solver's `saveat`, `tstops` | `collect(::AbstractVector{T})::Vector{T}` |
| `copyto!(y::Vector, x::AbstractVector)` | not passing | passes | `_state` | returns its first argument |
| `first(x)`, `last(x)` | not passing | passes | none | `::T` |

`length`, `x[i]`, `copy`, `fill`, `similar`, `copyto!` of two vectors, loops and `enumerate` pass as written. A typed comprehension over an open vector and `eachindex` of one do not.

# Findings

"Repaired" means: in this stage's library, with a gate. The open ones have their case in `cases.jl` (`logs/cases-stage.log`, `logs/cases-base.log`) or where it says.

| ID | Finding | State |
|---|---|---|
| 916 | A field that a trait does not declare, read at a box, was taken for a raise on purpose, so the package passed. | repaired, n299 |
| 917 | A box's declared fields could not be read or written where the trait's parameters are open. | repaired, n299 |
| 918 | A trait's default body was read at arguments of any type, not at those the operation declares. | repaired, n300 |
| 919 | An operation of another package's trait at the module's own member had no result. It is typed by the contract now, for operations that are not Julia's own functions. | repaired, n301 |
| 920 | **A wrong pass:** a result `Union{Self, Float64}` was read as if its first part were all of it. | repaired, n301 |
| 921 | **A wrong pass:** an own call at a union whose arms inference gave up on passed without a word. | repaired, n299 |
| 922 | **Open. The check passes and the build refuses:** a helper `R{typeof(s)}(s, n)`, or `R(f::All{A, B})`, of a value known only by its trait. The base has it too. In a build only the members' own types are concrete, and it does not split a call over the members of an `All`. ODECore's constructor met it: 2 errors in the trimmed ODE program, gone with a method that has a variable for the function's type. | proposal: the build splits a constructor's call over the members, and takes for `All{A, B}` the members both have. In julia, so not built |
| 923 | A struct's field beside a tuple or a splat, and a value that may be a tuple, stopped the check. | repaired, n298 |
| 924 | The check read a value known by its trait in a box only. So `x isa M` and dispatch below the trait were answered for the box and not for the members: an arm without a method passed. | repaired, n299; for an intersection of traits there is no stand-in still (T-200) |
| 925 | **A wrong pass:** a `Callable`'s signature was not held where the function came from a field or an assertion. | repaired, n298, n301 |
| 926 | **Open, of the design. Two traits that state one Base operation need joint methods.** `FloatLike` and `StateNumber` both state `+`, `-`, `*`, `/` with `Float64`; a value known by both ties, and the port writes 22 methods that only forward. | see below |
| 927 | Values and functions at traits, six rules: a test or an assertion at a second trait; a tie of two traits' methods, which passed and raised; a store by name asked every field's conversion; a callable member given to another checked package's function was taken for given code; a box at two signatures read as a recursion; a box of a struct that is no `Callable` passed and raised. | repaired, n299, n301. Open: a callable struct made of a function kept without a signature (case 927), a false refusal |
| 928 | **Open, of the design. A value of which nothing is declared cannot be called at a stated signature** in a fully typed package: the call is refused, and `@assume` refuses a function that is not known. A record for undeclared models meets it, and so will every port that takes a plain package's callable struct. | proposal below |
| 929 | Smaller ones, in the list below. | |
| 941 | **Open, the compiler.** A struct with a bounded parameter in one package makes code of another package rest on every membership of an unrelated trait. | proposal in "The first solve"; in julia, so not built |
| 942 | **Open, the compiler.** Code in an image that rests on "every membership of a set" never holds after a load, also where none was added. | the same |

**926, the proposal.** Rust and Swift do not meet this: an operation belongs to one trait, and a second trait that needs it names the first as its supertrait. Rust's reference: "anywhere a generic or trait object is bounded by a trait, it has access to the associated items of its supertraits" ([traits](https://doc.rust-lang.org/reference/items/traits.html)). So:
- first choice: a trait names Julia's operation by its supertrait (`StateNumber <: FloatLike`) and states only what is its own. Here that needs a `FloatLike` whose operations with a `Float64` say what they return;
- or the definition of the second trait makes the joint forwarder itself where both contracts state the same arguments. The check already recognizes such a method by its form.

**928, the proposal.** `@assume` takes a call of a value whose function is not known, where the statement gives the arguments' types and the result: `@assume f(du::V, u::V, p, t::Float64)::Nothing`. The list of assumptions then names it. It is what a Rust crate does at a foreign interface: it states the signature, and answers for it.

**929, one line each:**
- Open. A verdict can depend on what came after: a passed `sum(x -> abs2(x - m), sort(v))` over an open number is "not yet" once a plain package defines `+(::Any, ::Own)` (`probes/plusany.jl`: package `P`; two other packages keep their verdicts, and a `/` ends none; `logs/plusany.log`; on the base too).
- Open, a wrong pass, on the base too: the number of arguments makes a type, `total(zeros(dims...))` (case 929).
- Open. The first solve compiles again what ODECore's image held: findings 941 and 942.
- Open. TraitIndexing's getters return `Any` by design, so `sol.ps[:x]` cannot be typed.
- Repaired. A package trait that states a Base operation made later plain methods `op(::Any, ::Own)` of other packages refused, or left inactive at a load: 28 warnings from ChainRulesCore's in the network port's suite.
- Repaired. Each load compiled the ambiguity report again for each member's type, about 60 ms for ODECore (`src/composing.jl`).
- Open, on the base too. A question asked at a stand-in means nothing in another session, so a kept verdict that rests on one never holds: `comp`'s Numerics has 1 of 61. The stage's own two new questions did this to ten more, and are asked at the types under the bounds now (`logs/comp/order.log`).
- For the merge. A package's new extension needs an entry in every manifest in use, or its methods are refused at the load.

# Choices, mine

- The library: what a rule accepts, as in the table above. A joint forwarder is recognized by its form. A plain method outside a trait's stated arguments is its owner's.
- The port's traits `StateNumber`, `WideNumber`, `DualNumber`; the ForwardDiff extension; the joint methods.
- **What a user can notice in the port:**
  - a number type of one's own as a state needs a declaration (`@implement StateNumber MyReal`), also a subtype of `AbstractFloat`;
  - a state of integers, and any other real numbers, is solved at `Float64`;
  - a time span or a state item that is no real number raises an `ArgumentError`;
  - `t` of a `DiffEqArray` is a vector of numbers that `Float64` takes, so irrationals such as `π` do not fit;
  - a function or callback is asked for its signature when the problem is made, not at the first step;
  - `remake` takes `u0` as a vector.
- `Called` for undeclared models, so that the public API stays.

# What this library shows about the check's rules

The three smaller modules (TableCore, CSVCore, PlotCore) pass values of known types from one function to the next, and ask the check for tables of operations. ODECore keeps what it is given. It stores a user's function, a state, parameters and callbacks in structs with type parameters, and reads them again elsewhere, at another trait, at another number type or at two signatures at once. All the rules that were weak are about that second reading: what a struct's own bound says of a variable (781), what a field of a box is, what a kept function may be called at, what a value known by one trait is when it is asked for another. The base was weak there in both directions. It refused 8 entries for a bound written once instead of twice, and it passed programs that raise in six rules (916, 920, 921, 924, 925, 927). The second lesson is the number tower. A numeric library needs arithmetic between its own number and `Float64`, its trait states what `FloatLike` states already, and the design makes the author write the ties (926). The third is that no entry was stopped by Base's missing declarations first. The author's own missing types came first, in 53 of the 66.

# How to run

    tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- env ARM=stage bash <dir>/path.sh <label> [module…]     # the entries; ARM=base
    python3 entries.py logs/path-base.log logs/path-stage.log      # what each entry gained or lost;  owners.py <log> -v, faults.py <log>
    tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- env ARM=stage ENGINE=off bash <dir>/tests.sh            # the port's tests; ENGINE=on
    tools-local/onnode.sh -c 24 -m 100G -t 1:30:00 -- bash <dir>/gates.sh                                 # n293, n298 to n301, both arms
    tools-local/onnode.sh -c 4 -m 30G -t 1:30:00 -- bash <dir>/time.sh 9;  … checktime.sh 3;  … cases.sh
    tools-local/onnode.sh -c 26 -m 100G -t 1:30:00 -- env LIBS=ode-tw bash <dir>/twins.sh 2 <files>        # then ../decl/cmp.py

`basecalls.jl` asks Base's calls. `serve.sh`, `q.sh`, `restart.sh` keep a session on a node that answers questions about the port as it stands. `path-stage-modes.log` is from a root of its own (`XROOT`), whose copy of the port lies outside git. The port head that the log names, 6c81220, is therefore the design repository's commit and says nothing of the port. The copy's sources are the port's at ee63f2c. Only the mode line of `lib/TraitArrayTools/src/TraitArrayTools.jl` differs: `@warn_not_fully_typed @trait_module` for `@trait_module`. (Its `test/r2.jl` is the one of b76156a; the path test does not read it.)

    tools-local/onnode.sh -c 4 -m 30G -t 40:00 -- bash <dir>/ended.sh          # "The first solve": ended-, first-, every-<arm>.log, first-times.log, cell.log
