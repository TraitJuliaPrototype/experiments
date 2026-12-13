# gt42-review: probes for the review of the activation's cut (compiler §5.5, Julia change 301)

The probes of [the review of 2026-12-13](../../../writeup/reviews/2026-12-13-gt42-rule.md) (writeup branch `gt42-review`).
Run with the stub `Traits` package of `experiments/implementation` (`@trait`, `declare_membership`), on julia `next`.
The control for "the rule off" is the same package body declared in the session (`include`), where every
membership is walked as at a declaration.

## How to run

All on a compute node, after `source env.sh`; `ulimit -c 0`. `env.sh` exports `J` (vanilla); the scripts take julia `next`
(`JN=<binary>` overrides).

| Script | What |
|---|---|
| `run.sh <tag>` | P1, P1b, P2, P3 in fresh processes, one depot of its own (`wt/gt42-depot-<tag>`); `logs/probes-<tag>.txt`, the walk's log `logs/walk-<tag>.txt` |
| `p1.jl image\|session` | P1: patterns bounded by an image's set `S` as members of `S` (`Vector{Z}`, `GD.Tag{Z}`, `Core.Dynamic{Z}`; `Type{Z}` is refused), code compiled before at their bottom instances (`Vector{Union{}}`, `Tag{Union{}}`) |
| `p1b.jl image\|session` | P1b: the same, nothing called before: what a fresh session decides |
| `p2.jl QPR\|PQR\|PRQ` | P2: an image's set joining another package's set (left out), its own member and a later package's member walked, an unrelated package with a method at the outer set loaded in three orders |
| `p3.jl image\|session` | P3: 40 patterns bounded by `S`, members of `S`, and `Int` in `S` (`GP3_ORDER=member-first\|patterns-first` for the session) |
| `q2.sh <tag>` | question 2: `using TraitWorld` timed in FT-T1's form (`ftt1/load.sh`) and by E-531's script (`w145/loads/load.jl`), threads 4 and 1, `@time_imports`; `logs/q2-<tag>.txt` |
| `q2b.sh <tag>` | question 2: the same load on builds of the stages between E-531 and FT-T1 (`PAIRS="<julia tree>:<TraitWorld tree> ..."`, trees in `wt/`); `logs/q2b-<tag>.txt` |

## Results (2026-12-13, julia `next` fa961aba29, TraitWorld `unified` 4fc42fa; node csp14c01, load 79 to 81 of 128, 4 cores)

| Probe | Image (the rule) | Session (every membership walked) |
|---|---|---|
| P1: compiled before at `Vector{Union{}}`, `Tag{Union{}}`; both `isa S` after | 2 of 2 stale: compiled code, dispatch and `which` keep the fallback | 0 stale |
| P1b: nothing called before | `f(::S)` at both | `f(::S)` at both |
| P2: QPR, PQR, PRQ | all `:q` (sound) | — |
| P3: 40 patterns, compiled before at `B_k{Int}` | 8 stale (k = 33 to 40) | member first: 0; patterns first: 8 stale (k = 33 to 40) |

Question 2 (`logs/q2-q1.txt`, `logs/q2b-b1.txt`, `logs/q2b-b2.txt`), `using TraitWorld`, 3 fresh processes each after a warm-up:

| julia | TraitWorld | load | replays at the load |
|---|---|---|---|
| bfaf484f55 (2026-11-22 era) | 57879c3 (E-531's) | 48 to 49 ms | 238 |
| 58898c30b2 (FT-1) | 57879c3 | 621 to 636 ms | 18,511 |
| fa961aba29 (`next`) | 57879c3 | 426 to 432 ms | 10,494 |
| 58898c30b2 (FT-1) | dce6398 | 807 to 820 ms | 19,470 |
| c799ff701d (FT-3), f961bb34bd (FT-S1), db73dcb128 (FT-S3) | their stages' | 672 to 683 ms | 17,861 |
| fa961aba29 (`next`) | 4fc42fa | load.sh form 620 to 629 ms (threads 4 or 1); E-531's script 615 to 622 ms | 15,164 |
