# FT-L: the activation's two holes and the library's load (W-192; E-586, E-587, E-588)

The stage after [the review of the activation's cut](../../../writeup/reviews/2026-12-13-gt42-rule.md) (GT-42; compiler
§5.5). Trees: julia `ftl` (`wt/ftl-julia`, merged into `next` as 295757faa7) and `ftl-load` (`wt/ftl-load-julia`, not
merged: a rule change for review); TraitWorld `unified` 4fc42fa unchanged; this directory on experiments branch `ftl`.
Every run on a compute node (`tools-local/onnode.sh`, QoS standby), node csp14c01 or csp14c03 at a load of 77 to 85 of
128, 4 cores unless said.

## 1. The holes (E-586): merged

| Probe | What | `next` before (the review) | `ftl` f8be36adae |
|---|---|---|---|
| P1 | patterns bounded by an image's set, compiled before at their bottom instances and at nested ones (`Vector{Vector{Union{}}}`, `Tag{Tag{Union{}}}`, `Tag{Vector{Union{}}}`) | 2 of 2 stale | 0 of 6 stale; `Vector{Z}` and `Tag{Z}` walked, `Holder{Z}` and `Dynamic{Z}` left out (no value at the bottom) |
| P3 | 40 patterns bounded by a set, `Int` in it, compiled before at each `B_k{Int}` | 8 stale (image), 8 (session, patterns first) | 0, 0; the largest derived count 40 |

- **Hole A.** A pattern bounded by a set of the image is left out only where its bottom instance holds no value;
  otherwise it is walked as any membership. Not at the bottom instance alone, as the review proposed: the pattern at
  its own bottom instance (`Vector{Vector{Union{}}}`) is older than the image too (P1's nested values).
- **Hole B.** The search for the patterns bounded by the walk's sets passes over the entries until a pass adds none.
  `JULIA_MEMBERSHIP_LOG` prints `derived=` per walk; the library's largest is 11 (E-587's log).
- The corpus rows `W1` (P1) and `W2` (P3, as an image and declared in a session) run the probes in a fresh process
  (`probes/image_probe.jl`).
- Logs: `logs/probes-b1.txt`; the full run `logs/check-r1.log`, `logs/gates-r1.log` (with `gates-r1b.log`: n72, whose
  generated environment `w159/envs/H/demo` a fresh worktree lacks; `gates-n92b-*.log`: n92b's one failure in r1 is a
  flake of its two-thread yield case, 6 of 6 passes after it, 3 on this build and 3 on the heads),
  `logs/suites-r1.log`, `logs/m-builds-r1.log`.

## 2. The load (E-587): where the walk spends, and the cut

**The profile** (`load_prof.sh b1`; `JULIA_MEMBERSHIP_REPLAY_LOG`, one line per replay; `logs/replay-b1.log.gz`):

- `using TraitWorld` on `ftl` (the heads' rule): 0.614 to 0.633 s, 15,164 replays; with the walk's invalidation off
  0.468 to 0.477 s.
- **No replay ends code or lowers a cache entry.** Julia's invalidation log holds 47 instances, all from 4 method
  insertions; no `jl_membership_dispatch_walk` entry.
- **14,559 of the 15,164 replays (96 %) and 478 of 481 ms of replay time are of the methods whose variable another
  argument binds** (`_setindex!`, `get!`, `setindex!`, `convert`, `StepRangeLen`, …; compiler §5.5), each replayed at
  every set of each walk's closure (227 pairs of walk and set).
- 8,853 replays repeat a (method, signature) already replayed in the same activation (6,311 distinct). The derived
  walks of the kept forms repeat: `Dynamic{Z} where Z<:Solvable{T}` 14 times, `…<:Iterable{T}` 10 times.
- **The ports** (`portprof.sh b1`, `portclass.py`): at the ODE port's load and at NetworkDynamics', no replay of any
  image ends code. The time is mostly repeated derived walks: at TraitNonlinearSolve's activation Core's kept forms of
  `Callable` are walked once per membership whose closure reaches `Callable`, about 180 ms each, 2.56 s in all; walks
  whose member is the image's own type take 137 ms (ODECore) and 157 ms (TraitNonlinearSolve).

**The bisection** (`bisect.sh`, E-531's library TraitWorld 57879c3 held fixed, 3 fresh processes each; `logs/bisect.txt`):

| julia | `using TraitWorld` | replays |
|---|---|---|
| bfaf484f55 (E-531's era; the review's `q2b-b1`) | 48–49 ms | 238 |
| 196b8e344a (after the audit's commits of 2026-11-23) | 51–52 ms | 790 |
| 27f925b599 (2026-12-08, before e996deb31f) | 51–52 ms | 790 |
| e996deb31f | does not build (its fix is the next commit) | — |
| 125ce672a5 (e996deb31f with its fix) | 609–614 ms | 18,511 |
| 58898c30b2 (FT-1; the review's `q2b-b1`) | 621–636 ms | 18,511 |

The audit's soundness fixes cost about 3 ms; the replays of the methods whose variable another argument binds
(e996deb31f) cost about 560 ms.

**The cut** (`ftl-load`; a rule change, not merged; [the proposal](../../../writeup/plans/2026-12-13-activation-load-cut.md)):
four parts at an image's activation, each by a rule of compiler §5.5, each behind the control
`jl_set_membership_activation_cut(mask)` (a control for measurements):

| bit | part | why it changes nothing |
|---|---|---|
| 1 | a variable replay of a (member, set) runs once per activation | its signature is a function of the method, the set and the member; all walks of an activation run in one world |
| 2 | no variable replay at a set the image defines | its signature has the set in an invariant place (`Array{X}`); code compiled before the image does not name it; a wider call matched before (§5.5) |
| 4 | a walk of a (member, set instance) runs once per activation | the same replays at the same signatures in the same world |
| 8 | no walk of a member whose outermost type the image defines | every type under it names that type; no code compiled before the image is at one; a wider call matched before (§5.5); the image's code is validated with its memberships in force (P5) |

Results: `logs/cmp-b2r.txt` (bits 1 and 2, b2), `logs/cmp-b3.txt` (all four, b3). See §4.

## 3. The loads on the heads (E-588)

`loads.sh <label> [tree]`: Dates alone, `using TraitWorld`, E-515's session with the library loaded first and late,
the ODE port, the forks, NetworkDynamics; two runs each, one thread, an image already written. `logs/loads-t1.txt` is
the trial on `ftl` f8be36adae (the same code as the merged heads); `logs/loads-heads.txt` the run on `next` 295757faa7.

## 4. Dated results (2026-12-13)

**The cut on `ftl-load`** (fresh processes; 3 runs for the library, 2 for the others; TraitWorld 4fc42fa; node load 77 to 83
of 128). "Same" compares the sets of instances in Julia's invalidation log with the cut off.

| Load | off | parts 1+3 (mask 5) | same | all four (mask 15) | same |
|---|---|---|---|---|---|
| `using TraitWorld` | 0.586–0.634 s, 15,164 replays | 0.348–0.377 s, 6,605 | yes | 0.168–0.169 s, 1,392 | yes |
| the library late (E-515's work first) | 1,465–1,518 ms | 710–716 ms | yes (12) | 232–250 ms | yes (12) |
| the ODE port | 4,109–4,174 ms, 44,221 | 1,625–1,701 ms, 26,445 | yes | 426–439 ms, 1,392 | no: 2 fewer |
| the forks | 3,200–3,300 ms, 56,613 | 2,094–2,147 ms, 22,016 | yes | 1,623–1,752 ms, 12,628 | yes |
| NetworkDynamics | 7,956–8,536 ms, 83,344 | 5,225–5,409 ms, 52,989 | yes | 2,137–2,433 ms, 1,392 | no: 2 fewer |

- The 2 instances mask 15 keeps: TraitIndexing's `_read` at `Dynamic{SeriesProvider{Float64,Float64}}` and
  `Dynamic{ValueProvider{…}}`, its image's own code; part 4 alone keeps them (`why_read-b3.txt`); kept, each edge selects
  the same method in the loaded world (`why_read2-b3.txt`); with the walk they end in world 40596, by no replay the
  per-replay log flags.
- Probes on b3 (`probes-b3.txt`, `probes6-b3.txt`): P1, P3, P4, P5, P6 0 stale under every mask tried.
- Parts 2 and 4 skip the replays' updates of dispatch's own state (the fast-path bit, interferences): the plan's §4.

**E-588, the heads** (`loads-heads.txt`; julia `next` 295757faa7; one thread; 2 runs; load 75 to 81): Dates 35.7–39.5 ms;
`using TraitWorld` 620.6–624.1 ms; the library late 1,526–1,538 ms (12 of 121,821 ended), first 618–619 ms; the ODE port
4,351–4,354 ms; the forks 3,310–3,328 ms; NetworkDynamics 8,595–8,641 ms. Current numbers: [the evidence](../../../writeup/design/evidence.md), G-4.

**The seeding hazard** (found here): the trees' `usr/manifest/` files name the tree they were copied from, and a seeded
tree's build deleted `base/JuliaSyntax` in `julia-next`, `wt/ftl-julia` and `wt/w158-julia` (the heads' first rebuild
failed on it). The tool: [`tools/seedcheck`](../../tools/seedcheck/README.md).

## How to run

All after `source env.sh`, `ulimit -c 0`, on a compute node:

| Script | What |
|---|---|
| `build.sh <label> [tree]` | build a julia tree (default `wt/ftl-julia`) |
| `probes/run.sh <label> [tree]` | P1, P3, P4, P5 as images and in a session (`CUTCTL=1`: P4 also with the cut off) |
| `fullrun.sh <label>` | the corpus, the library, every gate, the ODE port's suite, the forks, the four trimmed builds |
| `load_prof.sh <label> [tree] [TraitWorld tree]` | the library's load: the per-replay log, the invalidation log, timed with the walk's invalidation on and off |
| `portprof.sh <label> <tree> <depot label>` | the ports' loads with the per-replay log (kept: `logs/portclass-b1-*.txt`, the sums by image and member, and the first 20,000 lines; the whole log is the script's to make again); `portclass.py <log>` sums it |
| `bisect.sh <commit>`, `bisect-all.sh [commits]` | a build of `wt/ftl-bisect` at the commit and E-531's library's load on it |
| `cmp.sh <label> [tree]` | `ftl-load`: the library's load under each mask (`CUTS`), the late session and the ports' loads with the cut on and off, the invalidated instances compared |
| `loads.sh <label> [tree]` | E-588 |

## 5. After the Opus review of the cut (2026-12-13): (C) and C-186, merged

[The review](../../../writeup/reviews/2026-12-13-activation-load-cut.md) (probes R1 to R12 and `statediff` in
`../ftl-load-review/`): parts 1 and 3 take; parts 2 and 4 left dispatch's fast path set (R8, R9 a wrong method, R10 a
missed ambiguity); a hole of the walk itself (R11, C-186). Built on `ftl-load`:
- **(C)** (1c5b5a157e): a membership part 4 leaves out walks in a clear-only mode (the walk's targets, its variable-bound
  methods and its derived patterns found as for a walk; each target's fast path cleared; no table scan); a variable replay
  part 2 leaves out clears its methods' fast paths.
- **C-186** (1c5b5a157e, 8bff51f9dd): a replay where a method more specific than the replayed one meets the member's
  signature treats the replayed method's instances there as replaced (cache entries lowered, instance fast path cleared).
  At an activation the image's own methods are inserted in the entries' world, which the replay at the world before does
  not see: the activation indexes them by name and the replay asks them too; a membership part 4 leaves out lowers each
  target's instances at the member's signature (conservative: it does not ask which method is more specific).
- The tool for C-186's pattern: [`tools/cachecheck`](../../tools/cachecheck/README.md) (on the heads: R11's entry only).

| Check (b5, julia `ftl-load` 8bff51f9dd) | Result |
|---|---|
| R1 to R12, masks 0 5 15 2 8 and the session (`../ftl-load-review/logs/summary-b5.txt`) | every probe as the session: R8, R9 0 stale, R10 ambiguous, R11 0 stale |
| `statediff`, masks 5 and 15 against 0 (`../ftl-load-review/logs/statediff-b5.txt`) | 0 differences at the library's load (27,929 methods) and the ODE port's (32,361) |
| the loads, mask 15 against 0, 2 runs (3 for the library), 4 threads (`logs/cmp-b5.txt`) | the library 0.184–0.215 s (0.641–0.680); late 261–273 ms (1,563–1,608), 12 ended either way; the ODE port 674–702 ms (4,298–4,399); the forks 1,335–1,388 ms (2,973–2,983); NetworkDynamics 3,466–3,661 ms (8,799–8,839) |
| the ended instances, mask 15 against 0 | equal at the library's load and the forks'; at the ODE port's and NetworkDynamics' the 2 TraitIndexing instances the review found benign (§5.2) |
| (C)'s cost: b4 (C without the activation's R11) against b3 (no C) | the ODE port 602–644 ms against 426–439 ms; the library 0.197–0.216 s against 0.168–0.169 s |
| the corpus with R8 to R11 (`logs/check-r2.log`) | 83 of 89, the 6 expected failures |
