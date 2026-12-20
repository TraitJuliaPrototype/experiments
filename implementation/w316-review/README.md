# w316-review: the review's probes of stage w316 (open issue 316; E-680 to E-682)

The fresh Opus review of stage w316 before its merge: [the review](../../../writeup/reviews/2026-12-20-w316.md) (design
branch `w316-review`). The stage: julia `w316` a55497b908 and 0d77133d45 off `next` d5d6167518 (`wt/w316-julia`, the
stage's build, not rebuilt); experiments `w316` 6e523989 (`../w316/`); TraitWorld `unified` 47e4f2b (`wt/w316-tw` is the
same commit). The controls: `next` d5d6167518 (`julia-next`) with TraitWorld 47e4f2b (`TraitWorld`), and vanilla
45b6d15e34 (`julia-vanilla`) for plain code.

Every run on a compute node (csp14c01, QoS standby, 4 cores, one job per script), 2026-12-20, load 11 to 17 on 128
cores; each log's header names its build. A count is from one run unless the table says otherwise.

## How to run

From the workspace root, `source env.sh`, through `tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- …`:

    bash experiments/implementation/w316-review/session.sh <label> <julia tree> <library tree> [part ...]  # E-680, E-682
    bash experiments/implementation/w316-review/q1.sh <label> <julia tree> [cidump constprop tests]         # E-681
    bash experiments/implementation/w316-review/builds.sh <label> <julia tree> <library tree> <prog>        # E-680 (trimmed)
    bash experiments/implementation/w316-review/sizes.sh <label> <julia tree> [app ...]                    # E-682
    bash experiments/implementation/w316-review/inval.sh <label> <julia tree>                              # E-682 (after sizes.sh)
    bash experiments/implementation/w316-review/apps.sh <label> <julia tree> [app ...]                     # E-682 (after sizes.sh)
    bash experiments/implementation/w316-review/appdump.sh <label> <julia tree>                            # E-682 (after sizes.sh)
    python3 experiments/implementation/w316-review/cidiff.py <dump a> <dump b> [<dump c>]                  # E-681, E-682 (login node, seconds)

- `session.sh` parts: `ways` (the stage's `../w316/prog/ways.jl`, every way), `variants` (`prog/variants.jl`),
  `variants2` (`prog/variants2.jl`), `crosspkg` (`prog/pkgs/`, from package images), `hooks` (`prog/hookcount.jl` and
  `ways.jl boxed`/`goodbox` with `JULIA_MEMBER_CHECKS_REPORT=2`), `boxpass` (`prog/boxpass.jl`, three runs each).
- `prog/widened.jl` and `prog/vadbg.jl` ran as one-line jobs (the command is in each log's header line):
  `JULIA_MEMBER_CHECKS_REPORT=2 julia --project=<library> prog/vadbg.jl`, `julia --project=<library> prog/widened.jl <way>`.
- `builds.sh` is `../w316/builds.sh` with this directory's programs and depot; `ARGSETS` names the binary's runs.
- **A trap met here** (and fixed in the scripts): a demonstrator's program defines `@main`, so a session that runs it
  with `-e 'include(app); main(args)'` runs `main` a second time with the script's own arguments. `plot.jl`'s second run
  wrote its PNG over `experiments/implementation/w135/apps/plot.jl` (the main checkout) for two minutes (14:20:16 to
  14:22:36), restored from git. The scripts now call `exit(main(...))`, as `../../tools/oracles/mbuilds.sh` does; the
  first `apps-*` runs were discarded.

## 1. The rule's reach, in a session (E-680)

`FW{P}` a member of `Grow` whose `gsz` returns `1.5` where `::Int` is declared (its check fails), `GW{P}` one whose check
passes. The rule: every use of `FW` through the trait raises its `ImplementError`. Logs: `logs/<part>-<label>.log`
(grep `ways: <way>:`, `variants: <way>:`, `variants2: <way>:`, `crosspkg: <fn>:`, `widened: <way>:`).

**The stage's table again** (`logs/ways-w316.log`, `logs/ways-next.log`): every row as the stage's README §1 states,
on both builds: on the fix `boxed`, `field`, `passed`, `splitw`, `atop` raise the member's `ImplementError` at the first
call and again; `goodbox` returns `2`, code `return 2`; `qnew` returns `1.5`; `mfield`, `elem`, `rawbox` raise the
assertion's `TypeError`.

**The review's variants:**

| Way | `next` | The fix |
|---|---|---|
| the box made in a closure (`closure`), a box captured by a closure (`capture`), a closure called where its type is not known (`closany`) | `1.5`, `1.5`, `TypeError` | `ImplementError` (all three) |
| a box in a `Union{Nothing, Dynamic{Grow}}` field (`ufield`) | `1.5` | `ImplementError` |
| a box of an intersection `Dynamic{All{Grow, Named}}` (`both`) | `1.5` | `ImplementError` |
| a box at a parametric trait's member, `Dynamic{PGrow{Int}}(PF(n))` (`pbox`) | `1.5` | `ImplementError` (`PF{Int64} cannot be a member of PGrow{Int64}`) |
| the box's constructor by `invoke` at a member (`invk`) | `1.5` | `ImplementError` |
| a member pushed into a `Vector{Dynamic{Grow}}` (`convbox`, a box made by `convert`) | `TypeError` | `ImplementError` |
| a box made in one package, called in another, both from images (`crosspkg` `use_a`); a box of the first package's member made in the second (`use_b`); the control (`use_good`) | `1.5`, `1.5`, `2` | `ImplementError`, `ImplementError`, `2` |
| the dispatch of the box's constructor at `GW`, then at `FW` (`seq`), and `FW`, `GW`, `FW` (`seq2`) | `TypeError` | `ImplementError` each time `FW` is boxed |
| `GV`'s box passes, then `gsz(::GV)` is redefined to return `2.5` (`world_redef`) | redefinition accepted; after: **`2.5`** | refused (`ImplementError: a method is refused`); after: `2` |
| `GU`'s box passes, then a method below its body changes (`world_below`) | accepted; after: **`2.5`** | refused (found after it, T-129); after: `2` |
| `FX` fails, then its method is fixed to return `3` (`world_fix`) | `1.5`, then `3` | `ImplementError`, then **`ImplementError`** again (the answer stays `failed`) |
| a method at a type variable `T <: Grow` (`tvar`), a keyword method at the set (`kw`) | `ImplementError` | `ImplementError` |
| **a method at `Union{Nothing, Grow}`** (`uarg`), **a field typed `Union{Nothing, Grow}`** (`utrait`), **a field typed `Tuple{Grow, Int}`** (`tfield`), **a method at `Vector{<:Grow}`** (`vecw`) | `1.5` | **`1.5`**, typed `Float64`, code `return 1.5`; the member never noted (answer `none`) |
| **a vararg at the set, `va(FW(n), GW(n))`** (`varg`; `widened` `vafw`) | `1.5` | **`1.5`**: the member noted and failed, the call left to dispatch (`dynamic Main.va(%1, %2)`), served by the cache entry `Tuple{typeof(va), FW{Int64}, Vararg{Grow}}` (`logs/vadbg-w316.log`, `logs/widened-w316.log`) |
| a vararg with the failed member second (`vagw`); a `@nospecialize(x::Grow)` method (`nspw`) | — | `2` (no error); `TypeError` (the entry `Tuple{typeof(nsp), Grow}`) |
| a box made at an abstract type that is no set, `mkabs(x::Thing) = Dynamic{Grow}(x)` (`absbox`); `invoke(Dynamic{Grow}, Tuple{Any}, x)` at a value not known (`invkany`) | `TypeError` | `TypeError`: inference resolves Core's constructor at the abstract type and inlines its `new`; no hook |

- `world_fix` on the fix: the failure stays after the member's method is fixed. The same through a method at the set,
  on both builds (`prog/worldfix.jl`, `logs/worldfix.log`, grep `worldfix: set:`): the box behaves as a method at the
  set does. Compiler §10.4 says "dispatch asks the hook again at its next miss, since a later declaration or method can
  make the check pass"; a fixed method does not (open issue 338).
- The trimmed programs (`builds.sh`, `logs/builds-<label>.log`, grep `positions`): `prog/positions.jl` (the Union, the
  Tuple, the element and the vararg) is refused on both builds, 4 errors, the vararg's call named (`unresolved call:
  the member FW{Int64} of Grow failed its check … from statement va(…)`); `prog/positions2.jl`, the same without the
  vararg, **builds on the fix with 0 errors and its binary prints `1.5` for `uarg`, `tfield` and `vecw`**, equal to the
  session (`logs/builds-w316p.log`; member checks: 52 passed, 0 failed, `FW{Int64}` never noted).

**The hook in plain code** (`logs/hooks-<label>.log`): a session that loads the library and runs plain code
(`prog/hookcount.jl`) notes no member and runs no check on either build (`member note lines 0`; `member checks: by the
queue 0, at dispatch 0`). `ways.jl boxed` on the fix: one note (`FW{Int64} at Grow | queued`), `by the queue 1, at
dispatch 2; passed 0, failed 3` (the queue's check, then dispatch asks again at each of the two calls); `goodbox`: one
note, one check, passed. On `next` both note nothing.

## 2. The const-result change on plain code (E-681)

`q1.sh` on the fix, `next` and vanilla (`logs/q1-<label>.log`):

| | vanilla 45b6d15e34 | `next` d5d6167518 | the fix 0d77133d45 |
|---|---|---|---|
| `Compiler/effects` (pass, broken, total) | 585, 4, 589 | 585, 4, 589 | 585, 4, 589 |
| `Compiler/irpasses` | 301, 9, 310 | 301, 9, 310 | 301, 9, 310 |
| `Compiler/inference`, `Compiler/inline` (E-674's oracle, `../w316/oracles-full/base.txt`) | 1846, 10; 358, 4 | the same | the same |
| `prog/constprop.jl`, 24 cases (result type, exception type, effects, statements) | one case differs from the fix (`even/odd`, 9 statements against 15) | equal to the fix in every case | — |
| the system image's native CodeInstances (`prog/cidump.jl`; `logs/cidump-<label>.txt.gz`) | 65,586 | 70,528 | 70,477 |

**The system image, instance by instance** (the 68,347 specializations the fix and `next` share; `python3 cidiff.py
logs/cidump-next.txt.gz logs/cidump-w316.txt.gz logs/cidump-vanilla.txt.gz`):
- result types that differ: **0**; effects that differ: **0**;
- exception types that differ: **3**, each `Core.kwcall` of `pipeline` with a named tuple of streams: `Union{}` on
  `next` and vanilla, `MethodError` on the fix. All three are where the fix differs from vanilla;
- inferred code that differs in size: 149 instances (63 smaller, 86 larger; −7,739 bytes in all); instances only on
  `next` 97 (17,643 bytes inferred), only on the fix 46 (2,109 bytes); all the inferred code −23,273 bytes of
  12,064,549. The image file `sys.so` −369,152 bytes (228,684,416 against 229,053,568, `ls -l` of the two trees).

## 3. Costs (E-682)

**The box passed on** (`prog/boxpass.jl`, `logs/boxpass-<label>.log`, grep `boxpass: precheck`): the function that
receives the box is compiled first; with `precheck`, `GW{Int64}` is used once through a method at the set before.

| | `next` | the fix |
|---|---|---|
| no check first | 173.4–177.8 ms; candidates `Any[]` | 167.9–178.0 ms; candidates `Any[GW{Int64}]` (joined after `through` was compiled) |
| a check first | 58.4–60.2 ms; candidates `Any[GW{Int64}]` | 60.9–62.1 ms |

The speed follows the candidates when the receiving function is compiled (compiler §7.2: "Which candidates a caller
splits over is fixed when it is compiled"), not the build: E-673's 61–64 ms on the fix comes from `../w316/prog/
boxcost.jl`'s order, whose first function (`boxsum`) boxes `GW` and so checks it before `boxpass` is compiled.

**The binaries' sizes** (`sizes.sh`, `logs/sizes-<label>.log`, `logs/sizes/<label>-<app>.size`, `.nm.gz`):

| | `next` | the fix (two runs) | difference | E-674 (the oracle) |
|---|---|---|---|---|
| report | 7,545,880 | 7,532,240; 7,532,112 | −13,640; −13,768 | −13,656 |
| plot | 7,157,312 | 7,142,760; 7,142,736 | −14,552; −14,576 | −14,768 |

- The difference is all in the section `.ldata`, the symbol `jl_system_image_data` (the image's serialized data):
  report −14,072 bytes, plot −14,960. `.text` differs by 64 bytes, the symbols by none (5,100 and 4,711 on both).
- In a session the report program compiles the same code of its own packages on both builds; Base's differs as in the
  system image: 97 specializations only on `next`, 51 only on the fix, 178 whose inferred code differs, the same 3
  exception types (`prog/appdump.jl`, `logs/appdump-<label>-report.txt.gz`, `cidiff.py`). The box's note adds no check
  to the report or plot programs in a session (`apps.sh`, `logs/apps-<label>.log`: 0 notes, 0 checks on both). So the
  bytes are the const-result change's, in the data of Base's code in the output (reasoned from these).
- Two runs of the fix differ by 128 bytes (report) and 24 (plot); this harness's sizes are 7 to 11 KB below the
  oracle's for the same build (another depot stack and environment), and the difference to `next` is the same in both.

**An invalidation-heavy load** (`inval.sh`, `logs/inval-<label>.log`): TraitWorld, TraitCSV, TraitTables and TraitMakie
from their images, three runs each: 179 entries in Julia's invalidation log, 12 method insertions, no member check, no
use left past the bound, on both builds. The ODE program in a session: `by the queue 2, at dispatch 0; passed 2` on
`next`, `by the queue 2, at dispatch 2; passed 4` on the fix (two members boxed at run time, checked once each).

## 4. Dated results

| Date | Build | Result |
|---|---|---|
| 2026-12-20 | julia `w316` 0d77133d45, `next` d5d6167518, vanilla 45b6d15e34; TraitWorld 47e4f2b | the stage's table reproduces; the box's rule holds in a closure, a Union field of boxes, an intersection, a parametric trait, by `invoke`, by `convert`, across packages, in three worlds; four positions of a method's signature (a Union, a Tuple, a vector's element) and a vararg's widened cache entry still return `1.5`, the positions also in a binary; plain code: 0 result types and 0 effects of the system image changed, 3 exception types; the box passed on is as fast as its candidates when compiled; the binaries −13.6 to −14.8 KB, all in the image's data |
