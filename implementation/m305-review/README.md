# m305 review: the probes of the Opus review of stage m305 (E-629, E-630)

The probes of [the review of stage m305](../../../writeup/reviews/2026-12-19-m305.md), W-196, the fix of open issue 305:
the member queue bounded as inference bounds a recursion (julia `m305` 46468e4086, against `next` b56b254372 and
vanilla 45b6d15e34). The stage's own probes and logs are in `../m305/`; these reuse its trait (`../m305/cases/common.jl`)
and the guard of `../w194/guard.jl`.

## How to run

All on compute nodes (`tools-local/onnode.sh`, QoS standby), from the workspace root; each script names its limits.

    bash experiments/implementation/m305-review/sagc.sh                      # E-630: Julia's static check of GC roots
    PLIMIT=120 bash experiments/implementation/m305-review/probes.sh <label> <julia tree> case...   # E-629
    bash experiments/implementation/m305-review/round2.sh                    # the second round (and vanilla's baseline)
    bash experiments/implementation/m305-review/round3.sh                    # the third round
    bash experiments/implementation/m305-review/build.sh <label> <julia tree> [prog ...]   # E-630: trimmed builds
    bash experiments/implementation/m305-review/nd.sh                        # E-630: NetworkDynamics' subset
    bash experiments/implementation/m305-review/gate.sh                      # gate n122 on the fix

- `cases/`: one file per case, on the stage's trait `Grow` (`gsz`, `gnext`; `gtwice` and `down` methods at the set).
  `run_case.jl <case>` runs its `act()`, lists the members holding an answer and, for `gnext`'s instances, the calls
  their cached code leaves to dispatch at a method at the set. `probes.jl` runs each case in a process of its own
  under 3 GB and `PLIMIT` seconds with the runtime's trace (`JULIA_MEMBER_CHECKS_REPORT=2`; on `next` the variable does
  nothing) and prints one summary per case.
- Depots: `wt/m305-review-depot/<tree>` (the review's own) over the workspace's shared depot.
- `prog/`: programs for the trimmed builds (`build.sh`, `--trim=safe`, the tree's `juliac-buildscript.jl`).

## Results (2026-12-19; compute node csp14c01; one run each)

### 1. Termination (E-629)

| Case | Shape | the fix | `next` | Log (grep) |
|---|---|---|---|---|
| `alt` | two families in turn, the growth copied from the noter | ends, 4 checked, 1 left | — | `probes-fix.log`: `alt: ok` |
| `chains` | three families; a member reached by two chains and two roots | ends, 9 checked, 6 left | — | `chains: ok` |
| `intup` | an integer parameter that grows | ends, 2 checked, 1 left | — | `intup: ok` |
| `intdown` | an integer parameter that decreases from 40 (400) | ends, 41 (401) checked, 1 left, 1.3 s (1.6 s) | — | `intdown: ok`; `probes-fix-n400.log` |
| `uniongrow` | growth through a union parameter | ends, 2 checked, 1 left | — | `uniongrow: ok` |
| `sets2` | the same type a member of two sets, each set's check reaching the other | ends, 4 checked, 1 left | — | `sets2: ok` |
| `foldplain` | the deeper member reached by a function inference evaluates at a constant | ends, 2 checked, 1 left | not ended in 90 s | `foldplain: ok`; `probes-next.log`: `foldplain: time` |
| `foldgrow` | the same function declared `@assume_effects :foldable` (true: it returns 2) | **not ended in 120 s**: 2,121 decisions traced, 1,288 left, 232 stack overflows | not ended in 90 s | `probes-fix.log`: `foldgrow: time, 120.2 s`; `probe-fix-foldgrow.short.log` (the full trace gzipped) |
| `lockgen`, `lockgen2`, `lockgen_dbg` | a generated function whose expansion calls the method at the set one level deeper | `GW{Int64}` refused: its `gnext` infers `Any` | the same | `probes-fix.log`, `probes-fix2.log`, `probes-next.log`: `infers its result as Any` |
| `gen0` | a generated function whose expansion reaches no member | passes | passes | `probes-fix3.log`, `probes-next3.log` (`round3.sh`) |

- `foldgrow`'s trace: each member left in its noter's check is then checked at dispatch while the evaluation runs, with
  no entry on the chain, so the next member is queued (`compared with -`), and the one after it left again
  (`probe-fix-foldgrow.short.log`: `| left`, then `| compared with - | queued`). The nested checks overflow the stack.
- Vanilla (`plain-vanilla.log`): the generator returns 2, the foldable function 2, also evaluated at a constant.

### 2. The guarantee (E-629)

| Case | Path to the faulty member GW^3 (left in GW^2's check) | Result on the fix | Log |
|---|---|---|---|
| `constleft`, `_inv`, `_splat`, `_inl` | the call left typed `Const(2)`; through a call, `invoke`, a splat, an inlining caller | raises GW^3's `ImplementError`; GW^3 noted again at a root (`by -`) and checked by the queue first | `probes-fix.log`, `probes-fix2.log` |
| `inl_fault` | `gnext` declared inline, `outer` compiled after the checks, `code_typed` and `fully_typed` before the run | raises; GW^3 noted again at a root | `probes-fix3.log` |
| `inl_fault2` | as `inl_fault`, nothing infers again before the run | **raises at dispatch, GW^3's first check** (`at dispatch 1; … failed 1`; never noted at a root) | `probes-fix5.log` |
| `inl_ok2` | as `inl_fault2` with no fault | returns 2; GW^3 checked at dispatch and passes | `probes-fix5.log` |

### 3. The cached code and `fully_typed` (E-629)

| Case | `outer` at GW^2, compiled | `outer`'s code (`code_typed`) | native `gnext` at GW^2 | `fully_typed(outer)` |
|---|---|---|---|---|
| `inl_a` | after the checks (GW^3 left in GW^2's check) | `Main.gtwice(%3)`, a dynamic call | 1 dynamic call | true |
| `inl_b2` | first, at the top level (a root) | no call of `gtwice` | 0 | true |

Logs: `probes-fix4.log`. GW^3 is checked and passes in both runs. Without `@inline` (`order_a`, `order_b`,
`probes-fix2.log`) the native code of `gnext` at GW^2 that the check inferred keeps no source, and the run compiles it
again at a root.

### 4. Open issue 307 (E-629)

| Order | the fix | `next` |
|---|---|---|
| `o307a`: AW{Int} first, its check queues BW{Int}, which then fails | AW passes; value 2 | the same |
| `o307b`: BW{Int} first (fails at dispatch), then AW{Int} | **AW refused**: `gnext's method at AW{Int64} infers its result as Any` | the same |

Logs: `probes-fix2.log`, `probes-next.log`. No growth: it ends on both trees.

### 5. The runtime's C, the builds, the suites (E-630)

| Check | Result | Log |
|---|---|---|
| static check of GC roots, `gf.c` and `gc-stock.c` | the fix: **5 findings in `gf.c`** (lines 9235, 9236 ×2, 9237, 9256: `cmp`, `nT`, `nX` held across `JL_UNLOCK`); `next`: 0 | `sagc-m305-julia.log`, `sagc-julia-next.log`: `checked: 2 files; findings:` |
| the globals' roots (`../w163/roots.sh`) | `jl_member_chain`, `jl_member_check_tasks` rooted (gc-stock.c) | `roots-m305.log` |
| `prog/rounds.jl` trimmed | refused: 20 verifier errors, unresolved calls of `GW`'s constructor and an invoke of `gsz` at a type inference limited | `build-fix.log`, `build-fix-rounds.build.log` |
| `prog/levels.jl` trimmed | refused: 2 errors, an unresolved invoke of `gsz` at `GW{GW{GW{GW{Int64}}}}` | `build-fix.log` |
| the member hook in a build's process (`prog/hookcheck.jl`) | **not installed**: `TraitWorld's __init__ ran: false; loaded from: …/TraitWorld/….ji`; no member decision traced in any of the three builds | `build-fix-hook-hookcheck.build.log`: `build process:` |
| NetworkDynamics' subset | exit 0; the two known failures (`diffusion_test`, `inhomogeneous_test`); 117 s; member checks in 9 processes: by the queue 66, at dispatch 58; passed 124, failed 0; left 0 | `nd-fix.log` |
| gate n122 on the fix | pass, each case in 0.7 to 1.6 s | `gate-n122-fix.log`: `n122_member_queue_ends: OK` |
