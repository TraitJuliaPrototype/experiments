# E-565: the ODE program with callbacks refused by its trimmed build (open issue 268)

The registry's row: `writeup/record/experiments.md`, E-565. The question: which change since the freeze makes
`w158/port/apps/ode_cb.jl` fail its trimmed build (4 errors, `hasmethod` at arguments typed `Any`, in the box's
signature check at its continuous callback's constructor), and does a fix at the rule give 0 errors?

## How to run (a compute node)

    tools-local/onnode.sh -c 4 -t 0:30:00 -- bash experiments/implementation/e565/check.sh <label>   # JL, TW, TDE choose the setting
    tools-local/onnode.sh -c 4 -t 0:30:00 -- env PROBE=session_patch.jl HASMETHOD_SRC=<tree>/Compiler/src/tfuncs.jl \
        bash experiments/implementation/e565/check.sh head                                         # a changed `_hasmethod_tfunc` in the session
    tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/e565/g6.sh <label>      # W-159's trimmed builds as setting I
    tools-local/onnode.sh -c 8 -t 0:40:00 -- bash experiments/implementation/e565/n74_both.sh        # gate n74 on the fix and on the head
    fix_gates.sh, fix_full.sh: the gates and the library's suite on the fix's worktree build

Each run has its own depot (`.julia-depot/agent-depots/i268/<label>`) stacked before the shared one.

## Results (2026-12-06; logs in `logs/`)

| Run | Build | Result |
|---|---|---|
| `head.log` | `next` 7abef35434, TraitWorld 313c7bd, TraitDifferentialEquations 21a5aa5 | 2 refusals: `Core._hasmethod(signature_type(f::Any, t::Any))` and its `_apply_iterate` |
| `headjl-oldlib.log` | the head's Julia, TraitWorld 42d60e1, TraitDifferentialEquations 06c28c3 (the freeze's library) | does not load (`TraitIndexing` fails to precompile): no split by trees |
| `head-session_patch-fixed.log` | the head, `_hasmethod_tfunc` from `wt/i268-julia` (the guard lifted under `closed_build(interp)`) | 0 refusals |
| `head-session_patch-control.log` | the head, `_hasmethod_tfunc` from the unchanged source | 2 refusals |
| `fix.log`, `fix_gates.log` | `next` 7334021510 built in `wt/i268-julia` | 0 refusals; gates n70, n72, n73, n74, n44 pass |
| `g6-builds-fix.log` | the same, `g6.sh fix` | the five programs 0 errors (2,922,640, 5,052,984, 5,502,288, 4,811,344, 4,605,944 bytes), outputs equal; twins 6, 80, 86, 8 |
| `n74_both.log` | the fix; the head | n74 passes in 41 s; on the head it refuses `ode_cb` (87 s) |
| `gates-fix.log`, `lib-fix.log` | the fix with TraitWorld 313c7bd | gates 110 and 9; the library's suite passes |
| `../w159/logs/g6-builds-e565.log` | `next` 7334021510 built in `julia-next`, TraitWorld 209da1e | the five programs 0 errors (2,922,568, 5,062,472, 5,479,008, 4,802,728, 4,596,808 bytes), outputs equal; twins 6, 80, 86, 8 |

The cause: the condition's signature `CondSig{U, T, P}` holds `Dynamic{IntegratorView{U, T, P}}`, a box of a set.
Since julia `next` 9970f8799a, `hasmethod`'s "no method" does not fold at types that name a set (compiler §4.8), also
in a closed build. At the branch of the affect function, a member by use of `Callable{CondSig, Float64}`, the check
then gave `Bool`; constant propagation of `_first_unmet` improved nothing, so the call at its widened arguments was
kept, and with it the body of `hasmethod(::Any, ::Any)`. The fix: a closed build's members are final (§7.6).
For current numbers: `writeup/design/evidence.md`.
