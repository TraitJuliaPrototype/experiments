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

65 of the 66 name no missing declaration of Base first.
