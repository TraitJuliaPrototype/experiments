# w336b-review: the review's recheck of stage w336b (E-704, E-705)

The Opus recheck of stage w336b, the fix of the w336 review's findings, so that `w336` and `w336b` merge together:
[the review](../../../writeup/reviews/2026-12-20-w336b.md) (design branch `w336b-review`). Code and probes only (the
design documents are paused). The stage: julia `w336b` f4e88f8980 (269f81d4c9 and a GC-root promise) off `w336`
d43528698c, built in `wt/w336-julia` ("the fix"); the baseline `w336` d43528698c built in `wt/w336b-base-julia`
("`w336`"); TraitWorld 47e4f2b (`wt/w316-tw`). Compute nodes csp14c01 and csp14c02 (QoS standby, 4 cores, one job per
script), 2026-12-20; each log's header names its build and the node's load. The A/B timings ran on one node,
alternating process by process.

## How to run

From the workspace root, `source env.sh`, through `tools-local/onnode.sh -c 4 -m 24G -t 0:50:00 -- …`:

    bash experiments/implementation/w336b-review/session.sh <label> <julia tree> <library tree> [old invariant pkg cost]  # E-704
    bash experiments/implementation/w336b-review/costab.sh <label> <tree A> <tree B> <library tree> [K]                     # E-705

- `old`: the w336 review's `../w336-review/prog/variants.jl` (`nspwide`, `nspalt`, `c197`, `c197ctl`, `twosets`,
  `uafield`, `kwc`, `invnestany`) and `../w336-review/prog/nsp347.jl nspfirst` twice; `logs/old-<label>.log`.
- `invariant`: `prog/invariant.jl` `invnsp`, `redef`, `pv3`, and `threads` with `-t 4` three times; `logs/invariant-<label>.log`.
- `pkg`: `prog/pkgs/PkgD336` written to an image (its workload calls a passing member, a failed one caught, and
  `precompile` at the failed one), then `prog/pkgload.jl` twice; `logs/pkg-<label>.log`.
- `costab.sh`: `prog/invariant.jl cost` on the two trees alternating, K rounds; `logs/costab-ab.log` (five rounds),
  `logs/costab-entries.log` (one round, with the live cache entries). The program's `cost` way was corrected twice
  before these logs (its first loop was folded by inference; then its calls were split by method): only the logs above
  measure dynamic calls.

## 1. The rules against the review's cases and variants (E-704)

`FW` fails its check at `Grow`; `GW`, `GV`, `GU` pass. "dynamic" is a call through `invokelatest` or at a value typed
`Any`. Logs `logs/old-*.log`, `logs/invariant-*.log`, `logs/pkg-*.log` (grep the way's name).

| Case | The rule | `w336` d43528698c | The fix f4e88f8980 |
|---|---|---|---|
| `nspwide` (C-198): `nsp(GW)` inferred, then `nsp(FW)` dynamic | FW's `ImplementError` | `TypeError` | `ImplementError` |
| `nspalt`: `nspf`, `nsp(GW)`, `nsp(FW)` dynamic | the same | `ImplementError`, `2`, `TypeError` | `ImplementError`, `2`, `ImplementError` |
| `nsp347.jl nspfirst` (347), twice | the same | entry `Tuple{typeof(nsp), Grow}` before and after; `1.5`, `1.5` | no entry before or after; **`1.5`, `1.5`** (the stage's 352) |
| `c197`: `uv2(VG{Int}(), GW)`; `c197ctl` | `3`; `3` | VG's `ImplementError`; `3` | `3`; `3` |
| `twosets`: `un(x::Union{Grow, Named})` at FW (348: any one that holds) | `1` | `ImplementError` | `1` (`Grow` failed, `Named` passed) |
| `uafield`, `kwc`, `invnestany` | `ImplementError` | `ImplementError` | `ImplementError` |
| `invnsp`: `invoke(nsp, Tuple{Grow}, GW)` dynamic, then at FW dynamic, inferred, again | `2`, then FW's error | `2`, `ImplementError` ×3 | the same |
| `redef`: `nsp(GV)` and `va(GV, GV)` pass; `gsz(::GV)` redefined to `2.5`; `nsp(GU)` passes; a method below `GU`'s body changed to `2.5` | both changes refused (traits §5.10; T-129: found after); the values stay `2` | GV's refused, `2`; **GU's change accepted**: then `TypeError`, `ImplementError` | both refused; `2`, `2`, `2`, `2` |
| `pv3(x::Union{AbstractVector{T}, PGrow{T}}) where T` at `WQ{Int}` (an `AbstractVector{Int}` failing `PGrow{Float64}`) | the match through `AbstractVector{Int}`: `Int64`, WQ not asked | `Int64` (env `svec(Int64)`), not asked | the same |
| `threads`: 4 threads, two calling `nsp(FW)` and `va(FW, GW)` 200 times each, two `nsp(GW)`, `va(GW, GW)`; three processes | every FW call raises the `ImplementError`; every GW call `2` | FW: `ImplementError` and **`TypeError`** mixed; GW `2` ×800 | FW: `ImplementError` only; GW `2` ×800; no hang (`timedwait` 120 s: `ok`) |
| `pkg`: PkgD336 from its image (workload: `nsp(GW)`, `va(GW, GW)`, `nsp(FW)` caught, `precompile` at FW); then `nsp(FW)`, `va(FW, GW)`, `nsp(GW)`, `nsp(FW)` dynamic | FW's error each time; GW `2` | no entry loaded; `ImplementError`, `ImplementError`, `2`, **`TypeError`** | no entry loaded; `ImplementError`, `ImplementError`, `2`, `ImplementError` |

## 2. Costs (E-705)

`logs/costab-ab.log` (five rounds, the two builds alternating on csp14c02, load 0.4 to 0.7), 4,000 dynamic calls at
4,000 `Val` types never seen, then the same calls again (ms), and a loop of 2,000 calls at the failed member:

| Case | `w336` | The fix |
|---|---|---|
| `fs(x::Grow, @nospecialize(y))` (and `fs(::Grow, ::Int)`), first / again | 26.19–26.37 / 0.19–0.20 | 46.13–50.53 / 0.46–0.52 |
| `vs(x::Grow, ys...)`, first / again | 38.04–42.51 / 0.67–0.83 | 35.33–36.49 / 0.89–1.01 |
| `fp(x, @nospecialize(y))`, no set (plain dispatch), first / again | 0.21 / 0.18–0.19 | 0.23–0.24 / 0.20–0.21 |
| a failed member's call in a loop, ns per call | 4,212–4,419 | 4,265–4,484 |

Live cache entries after the loops (`logs/costab-entries.log`): `fs` 1 on `w336`, 4,000 on the fix; `vs` 4,000 on
both; `fp` 1 on both.

## 3. Findings

- **357** (to record; a cost of the invariant's form, no wrong value): the fix keeps the entry of a method at a set at
  the call's own types at every position, the positions no set types included. A method at a set with an argument Julia
  caches wider (`@nospecialize`, a `Function` it only passes on) keeps one entry per type of that argument: `fs` 4,000
  entries where `w336` has one, its first calls 46–51 ms against 26 ms, and its hits 0.46–0.52 against 0.19–0.20 ms
  per 4,000 (§2). The invariant needs exactness only at a set's positions: an entry `Tuple{typeof(fs), GW{Int64}, Any}`
  serves no other member. Proposal: `cache_with_orig` only where widening would reach a set's position, the other
  positions widened as Julia does.
- **352** (the stage's, confirmed; the triaged class): `nsp347.jl nspfirst` returns `1.5` twice on the fix with no
  cache entry before or after, as on `w336` (with its entry) and on `next`. A wrong value, and an instance inferred
  `Int64` that returns a `Float64`.
- **353** (the stage's, answered): only an over-eager check, no wrong value. The test decides only whether to skip a
  set's member of a `Union` because a member without a set holds. It skips only where a match through that member
  exists: at the match's own binding, or for some binding where only that place binds the variable. The call's
  argument there is a concrete type, so an operation called on it in the body is a direct call, as at any concrete
  type. A static parameter bound through the set's member while the test skips it was not met: `pv3`'s match binds
  `T = Int64` through `AbstractVector{T}`.

## 4. Dated results

| Date | Build | Result |
|---|---|---|
| 2026-12-20 | julia `w336b` f4e88f8980 against `w336` d43528698c, TraitWorld 47e4f2b | every case and variant as the rules say but 352 (`1.5`); on `w336` the C-198 cases, a package image's entry, concurrent calls and a change below a body gave `TypeError` or an accepted change; a failed member's loop costs the same; a set's method with a `@nospecialize` argument keeps 4,000 entries (2.4× slower hits) |
