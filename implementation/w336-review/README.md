# w336-review: the review's probes of stage w336 (open issues 336, 337; E-694, E-695)

The Opus review of stage w336 before its merge: [the review](../../../writeup/reviews/2026-12-20-w336.md) (design branch
`w336-review`). The stage: julia `w336` d43528698c off `next` 0d77133d45 (`wt/w336-julia`, the stage's build, not
rebuilt); experiments `w336` 6f086968 (`../w336/`); TraitWorld `unified` 47e4f2b (`TraitWorld`). The control: `next`
0d77133d45 (`julia-next`). Every run on compute node csp14c01 (QoS standby, 4 cores, one job per script), 2026-12-20,
the node's load 53 to 69 (other jobs); each log's header names its build.

## How to run

From the workspace root, `source env.sh`, through `tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- …`:

    bash experiments/implementation/w336-review/session.sh <label> <julia tree> <library tree> [table] [variants]   # E-694
    [WITH=without] [SHAPES="flat nested"] bash experiments/implementation/w336-review/costcause.sh <label> <tree A> <tree B> <library tree> [K] [N]  # E-695

- `table`: the stage's `../w336/session.sh` on the tree, its log moved to `logs/positions-<label>.log`.
- `variants`: `prog/variants.jl <way>`, each way in a fresh process, `logs/variants-<label>.log` (grep `variants: <way>:`).
  The program was extended after these runs with the `nspfirst` way and its cache dumps; the ways of the logs are unchanged.
- `prog/nsp347.jl nspfirst`: the program as it stood when `nspfirst` returned `1.5`, kept as it is, since the file's
  other definitions decide whether the wide entry exists before the first call (`logs/nsp347-<label>.log`, two runs each;
  `JULIA_MEMBER_CHECKS_REPORT=1 julia --project=TraitWorld prog/nsp347.jl nspfirst`). `prog/nested.jl` and
  `prog/nspdbg.jl` are the attempts to find a smaller form (`logs/nested-*.log`, `logs/nspdbg-fix.log`): none reproduces.
- `costcause.sh`: `prog/dispatchcost.jl` (the stage's, with a third shape `nofree`), the two builds alternating process
  by process; `WITH=without` runs it with no trait package (no hook: none of the fix runs).

## 1. The rule's reach (E-694)

**The stage's table again** on the fix (`logs/positions-fix.log`): every row as the stage's README §1 states (the
composite ways, the vararg, `@nospecialize`, the repeated calls raise; `tvdyn`, `vecdyn` `1.5`, open issue 342; the
controls `2`).

**The review's variants** (`logs/variants-next.log`, `logs/variants-fix.log`):

| Way | `next` | The fix |
|---|---|---|
| a `UnionAll` field `g::Vector{<:Grow}` (`uafield`) | `1.5` | `ImplementError` |
| a member in a `NamedTuple{(:a,), <:Tuple{Grow}}` (`ntup`) | `1.5` | `ImplementError` |
| a parametric member at a nested position, `Vector{<:PGrow{Int}}` (`pnest`) | `1.5` | `ImplementError` (`PF{Int64} cannot be a member of PGrow{Int64}`) |
| a keyword method `kwv(v::Vector{<:Grow}; k)` (`kwc`) | `2.5` | `ImplementError` |
| `invoke(iv, Tuple{Vector{<:Grow}}, …)`, inferred (`invnest`) and at a value not known (`invnestany`) | `1.5`; `TypeError` | `ImplementError`; `ImplementError` |
| a `Union` of two sets, `un(x::Union{Grow, Named}) = 1`, `FW` passing `Named` and failing `Grow` (`twosets`) | `1` | **`ImplementError`** (both sets asked) |
| C-197's remainder, `uv2(VG{Int}(), GW(n))` (`c197`); the same with no type variable (`c197ctl`) | `3`; `3` | **`ImplementError`**; `3` |
| the static parameters a match binds (`c197env`): `uv2` at `(VG{Int64}, GW{Int64})`; at `(GW{Int64}, GW{Int64})` | `svec(Int64)`; `svec(T)` | the same |
| a vector of boxes, of wrappers, a `Pair` of a passing member at the place (`boxnest`, `wrapnest`, `pairw`) | `2` | `2` |
| `GW`'s inferred call first, then a dynamic call at `FW` (`vawide`, `vlwide`) | `ImplementError` | `ImplementError` |
| `nsp(GW)` inferred first, then a dynamic `nsp(FW)` (`nspwide`) | `TypeError` | **`TypeError`** (the entry `Tuple{typeof(nsp), Grow}` made by `GW`'s call serves `FW`) |
| `nspf` (`nsp(FW(n))`), then a dynamic `nsp(GW)`, then a dynamic `nsp(FW)` (`nspalt`) | `1.5`, `2`, `TypeError` | **`1.5`**, `2`, `TypeError` |

**The wrong value of `nspalt`, located** (`prog/nsp347.jl nspfirst`; `logs/nsp347-fix.log`, `logs/nsp347-next.log`,
the same in two runs on each build): before any call, the method cache holds a live entry `Tuple{typeof(nsp), Grow}`
(min world 41191 on the fix, made while the file's definitions ran; its maker is not located), serving the instance
`nsp(::Grow)` (rettype `Int64`, native code, worlds from 41076). `nspf(3)` returns `1.5`; FW's check fails in the
queue, the call is left to dispatch (`dynamic Main.nsp(%1)`), and **the entry is still live after the failure**; dispatch
never asks the hook (`member checks: by the queue 1, at dispatch 0; failed 1`) and the instance whose inferred result is
`Int64` returns `1.5`. In `prog/nested.jl` and `prog/nspdbg.jl`, where no such entry exists before the call, `nspf`
raises the `ImplementError` on the fix (`logs/nested-fix.log`, `logs/nspdbg-fix.log`; on `next` the assertion's
`TypeError`).

**Ending the wide entries in a hot loop** (`hotloop`): 200,000 dynamic calls `nsp(::GW)`: 94.2 and 94.3 ns per call
on `next` before and after one failure, 94.1 and 94.7 on the fix; a failing and a passing call alternating, 4,178 and
4,114 ns per pair.

## 2. The cost of open issue 343 (E-695)

`logs/costcause-ab.log` (with the library, `next` and the fix alternating, five rounds each, 4,000 first calls, ms):

| Shape | `next` | the fix |
|---|---|---|
| `nested` `h(([i], (i, Val(i))))` | 35.9–36.4 | 37.7–38.5 |
| `nofree` `h((Ref(i), (i, Val(i))))` (an `Int64` below the top, 16 membership entries on its chain with the library: `../w336/logs/members-on-chains.log`) | 34.6–36.5 | 37.8–39.5 |
| `flat` `h(Val(i))` (no member at any depth: the fix makes no lookup) | 31.7–32.5 | 34.3–35.4 |

`logs/costcause-without.log` (no trait package; no hook; none of the fix runs):

| Shape | `next` | the fix |
|---|---|---|
| `flat` | 36.1–37.2 | 33.7–35.7 |
| `nested` | 37.9–38.7 | 35.4–36.8 |

The fix is slower by about as much at `flat`, where it makes no lookup, as at `nested`, and faster with no library:
the two builds differ by several percent on this case whatever the hook does. The lookup's own cost is the stage's
profile's (`../w336/logs/perf-*-nested.txt`: `_gf_invoke_lookup` 1.33 % against 2.15 %), not the timings' difference.

## 3. Dated results

| Date | Build | Result |
|---|---|---|
| 2026-12-20 | julia `w336` d43528698c, `next` 0d77133d45, TraitWorld 47e4f2b | the stage's table reproduces; six composite variants raise on the fix; a Union of two sets and C-197's remainder raise where `next` returns; a wide entry live before a member's first use survives its failure and returns `1.5` on both builds (open issue 347); the hot loop's speed unchanged after a failure; open issue 343's timing difference is a difference of the builds (`flat` the same) |
