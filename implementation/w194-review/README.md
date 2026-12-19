# W-194 review: the probes of the Opus review of stage w194 (E-624, E-625)

The probes of [the review of stage w194](../../../writeup/reviews/2026-12-19-w194.md), the fix of compiler C-194 and
open issue 302 (julia `w194` b56b254372, against `next` 6e824067fa and vanilla 45b6d15e34). The stage's own probes and
logs are in `../w194/`; these reuse its guard (`../w194/guard.jl`), its gates (`../gates/n119` to `n121`) and its
pattern probes.

## How to run

All on compute nodes (`tools-local/onnode.sh`, QoS standby), from the workspace root; each script names its limits.

    bash experiments/implementation/w194-review/rshapes.sh         # item 1: rshapes.jl on the fix, vanilla, next
    bash experiments/implementation/w194-review/confirm.sh         # item 1 in trimmed-build processes; 305, 306
    bash experiments/implementation/w194-review/p_rounds_both.sh   # item 4: where p_rounds spends its time (E-625)
    bash experiments/implementation/w194-review/ode_build.sh       # item 2: the ODE build with every named instance
    bash experiments/implementation/w194-review/instances.sh       # item 3: every code instance, system image, a port
    bash experiments/implementation/w194-review/final.sh           # item 3 by image origin; nsig; p_fullytyped
    bash experiments/implementation/w194-review/gates_base.sh      # items 5, 6: the gates, Base's tests
    bash experiments/implementation/w194-review/hetero.sh          # item 1: a heterogeneous tree, plain abstract type

- Depots: `wt/w194-review-depot/<label>` (the review's own), stacked over the workspace's shared depot.
- **Edit no script a running job reads.** `rshapes.jl`'s shape `nsig` was changed (entered from a concrete caller)
  while `confirm.sh` ran: its `vanilla-closed` and `next-closed` rows of `nsig` use the new form, the `fix-closed` row
  the old; `final.sh` ran the new form on all three (`logs/final.log`).
- `ode_named.jl` (an in-process build of the ODE program) does not reproduce the build: in a session the closed
  build's process state differs (`--output-o`), and the verifier refuses `solve`'s call (`logs/ode_named-*.log`). Kept
  as a record; `ode_build.sh` runs the real build instead.

## Results (2026-12-19; compute node csp14c01; one run each)

### 1. The bound against inference's rule (E-624)

`rshapes.jl`: nine shapes the stage's do not cover, plainly, as a trimmed build's queue (`trim`) and in a process of a
trimmed build (`closed`, `--trim=safe`), each under 3 GB and 90 s (`next`: 60 s). Instances of the shape's methods after
the queue; named/followed/left from `JULIA_NAMED_INSTANCES_REPORT`.

| Shape | the fix (plain, trim, closed) | vanilla | `next` |
|---|---|---|---|
| `chains` (a callee reached by several chains) | ends, 30; 8 named, 5 followed, 3 left | 16 | ends, 68 |
| `three` (three methods in a cycle) | ends, 20; 4, 3, 1 | 8 | killed at 3 GB (42 s) |
| `twosite` (two call sites, two kinds of growth) | ends, 23; 6, 2, 4 | 14 | ends, 138 |
| `swap` (growth moved between positions) | ends, 12; 2, 1, 1 | 7 | ends, 27 |
| `intmut` (an integer parameter through two methods) | ends, 8; 3, 2, 1 | 6 | not ended in 60 s |
| `unionmut` (a union through two methods) | ends, 8; 3, 2, 1 | 6 | not ended in 60 s |
| `roots` (#57873 entered at three roots) | ends, 8; 2, 1, 1 | 6 | killed at 3 GB (48 s) |
| `nsig` (`@nospecializeinfer`, dynamic call in its widened code) | 1 instance, none named | 1 | 1 |
| `deep` (positions exchanged, finite) | ends, 2; none named | 2 | 2 |

Logs: `logs/rshapes-{fix,vanilla,next}.log`, `logs/rshapes-*-closed.log`; each run's output in `logs/rshapes-*/`.
`nsig` did not reach the closed build's call at its own types (no instance named on any tree, in either form): the path
is not exercised by it. `hetero.jl` (a recursion over a heterogeneous tree at a plain abstract type) is a dynamic call
on all three trees, refused alike (`logs/hetero.log`): it does not reach a split either.

### 2. The ODE build's three flows

`ode_build.sh`: the ODE program's trimmed build on the fix with the driver `drv/` (the tree's build script, after the
queue's report is redefined to print every named instance; `activate_codegen!` runs the build's compiler in that
world). `logs/w166c-rv-fix-ode.build.log`: the same build as the stage's (`closed build: 4 rounds, 208 types forgotten,
1139 flows`, `instances 1303`), 21 named instances in four queues (12, 4, 3, 2), every one followed; no method has
instances at more than one depth in a queue (`  NAMED`). `next`'s bound (four depths per method) follows each of them,
so the queue's decisions in this build are the same on both trees: the three flows do not come from this build's queue.

### 3. What images keep (E-624)

`instances.sh`, `final.sh`: every code instance of a fresh process, the system image alone and after
`using TraitWorld, TraitTables` (the table port), on the fix and on `next`; gensym numbers normalized. Counted by origin
(`image true`: loaded from an image), `logs/final.log`, `logs/instances_image_diff.txt`:
- the system image: 20,955 instances from the image on `next`, 20,956 on the fix; outside the compiler's own code,
  `next` alone has `Base._string(String, String, Symbol)` and `throw_boundserror(Memory{WeakRef}, Tuple{Int64})`, and
  each has its compiler queue's dictionary type (`IdDict{Any, Vector{Int64}}`, `IdDict{MethodInstance, Any}`);
- the two packages' images: 1,014 instances on both; one differs on each tree, both at the compiler's own types
  (`IdDict{MethodInstance, Any}`'s constructor on `next`, `isequal` of two `TypeName`s on the fix): no instance of the
  packages' code differs.

### 4. `p_rounds.jl` located (E-625)

`p_rounds_trace.jl` (the stage's `p_rounds.jl` with a line per step and the library's member hook traced): the build's
check of `main` starts, and the hook is asked for `GW^1`, `GW^2`, … one member a level deeper at each call, `GW^3800` on
the fix and past `GW^3000` on `next` within 120 s, all while the check runs (`logs/p_rounds_trace-{fix,next}.out`:
`hook 3800: GW^3800`). The closed build's rounds are bounded at 16; thousands of checks in one check are the member queue
drained inside it (open issue 305), not the rounds.

Open issue 305 on both trees (`confirm.sh`): `p_member.jl`'s `use(GW(1))` does not return in 60 s, its checks traced up
to 2,100 on the fix and on `next` (`logs/confirm.log`). Open issue 306 on vanilla: the shape `closure` does not end in
60 s, plainly and as a trimmed build's queue, at about 480 MB (`logs/confirm.log`: `vanilla closure`).

### 5, 6. The gates and Base's tests

`gates_base.sh`, `logs/gates_base.log`: n119 to n121 pass on the fix (42 s, 2 s, 41 s) and on vanilla (40 s, 2 s, 2 s);
on `next` n120 fails (the image's process killed at 3 GB in 37 s) and n121 fails (the build killed at 6 GB in 184 s).
n119 on `next`: the stage's `../w194/logs/gates-next.log`. Base's `ambiguous`: 153 pass,
6 fail, 3 broken on the fix and on `next`, 155 pass, 3 broken on vanilla; `detect_ambiguities(Base)`: the same four pairs
on the fix and `next` (`base/declared.jl:432` against `:464` for `Comparable`, `Arithmetic`, `Equatable`;
`boot.jl:482` against `declared.jl:617`), 0 on vanilla. `Compiler/inference`: 1,846 pass, 10 broken on the fix (77 s)
and on vanilla (67 s).

### `fully_typed` at the stage's programs (its p6)

`final.sh`: `fully_typed(main, (Vector{String},))` at `prog/tt8.jl` and `prog/tt.jl` answers "not fully typed" on the
fix, naming the call at `Tuple{String, String, String}` as an unresolved invoke, as the trimmed build does
(`logs/final.log`, `logs/p_fullytyped-fix.log`). On `next` the check of `tt8`, the first, does not return: killed at
4 GB in 82 s, nothing printed (`logs/final.log`: `guard: memory`).
