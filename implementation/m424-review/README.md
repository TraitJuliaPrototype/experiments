# m424-review: the review of stage m424 (E-815 to E-824; findings 465 to 471)

The review: `writeup/reviews/2026-12-23-m424.md` (design repository, branch `m424-review`). This page says what ran.

## Builds (the first line of each log names its build)

| label | julia | what |
|---|---|---|
| `m384` | 91711cfeda, `wt/m384-julia` | the stage's baseline |
| `m424` | 751b8964a9, `wt/m424-julia` | the stage |
| `w352c` | 89d9f2c4a3, `wt/w352c-julia` | `w352b`, now `next` |
| `merge` | b66ba5288f, `wt/m424r-julia` | m424 merged with 89d9f2c4a3; no conflict; local branch `m424r-merge` |
| `probefix` | 1f729e91a3, the same tree | the merge with `probe-fix.patch`, the fix tried for 465 and 467; a probe, not a stage |

| `m424b` | f428b3f1cd, `wt/m424-julia` | the stage's second part, run by its builder with these programs |
| `m424c` | f428b3f1cd, `wt/m424-julia` | the same commit, run in the recheck |
| `fix472` | f428b3f1cd with the change to `tfuncs.jl` of `recheck-fix.patch`, `wt/m424r-julia` | the fix tried for 472; a probe |
| `fixcost` | the same with the patch's change to `jltypes.c` too | the shortcut tried for 471; a probe |

Library: TraitWorld f09d0c3 (`wt/ne8b-tw`), read only. Depot: `wt/m424r-depot`.

## Programs

Each script takes a label and the tree in `JT`. Run through `tools-local/onnode.sh`.

| E | what | how | result |
|---|---|---|---|
| E-815 | 84 own conditions through "none, member, ended, again", a process each | `cases.sh` | right: m384 23, m424 53, merge 53, probefix 76. Processes that die: 51, 12, 12, 3 |
| E-816 | the world in which inference asks | `run.sh <label> worlds ranges w0 reflworld` | m424: 1 row wrong (465, after the membership ended); probefix: OK; `reflworld`: 466, on m384 too |
| E-817 | what plain code pays | `run.sh <label> cost`; gate n193 | 467, 469, 471 |
| E-818 | values made before the membership ended, used after | `run.sh <label> ended` | only an application written out raises; no error inside the compiler |
| E-819 | the error of an application asked again against a first one's | `run.sh <label> errors` | 9 cases, 0 differ |
| E-820 | callers in a package's image; a trimmed program | `images.sh`, `trimmed.sh` | images right: m384 0 of 12, m424 7, merge 7, probefix 12; trimmed: as the session |
| E-821 | an application that asks a member unchecked, failed, under check | `run.sh <label> member` | merge and probefix: OK |
| E-822 | the gates of m424 and w352b, n90 to n92, n98, and n192, n193 | `gates.sh` | merge: all pass but n192, n193; probefix: all pass |
| E-823 | 440 as a user meets it | `run.sh <label> field440` | wrong on every build |

## The recheck of f428b3f1cd (E-824)

| what | how | result |
|---|---|---|
| the 84 conditions, and 10 with several bounds | `cases.sh <label>` | m424c: 81 of 84 (the three are 470), 7 of 10 (472); fix472 and fixcost: 91 of 94 |
| 37 calls proved foldable whose method the value behind an abstract field or parameter decides: the first evaluation asks, the second finds dispatch's cache | `PROG=second cases.sh <label>` | 36 right, 35 of them folded at some state. The one wrong, `rtype_f`, asserts `:foldable` over a return type; plain Julia keeps it as well |
| the same calls in a package's image; the membership loaded before, after, declared, ended | `images2.sh <label>` | m424c: 16 of 20, the four are 472; fix472: 20 |
| what the counter sees: 55 hidden questions, evaluated twice | `run.sh <label> counter` | 37 change and are counted at the second run; 3 change and are not: a hidden callee, `invokelatest`, a return type |
| the bits: random declarations, applied in every state against a twin that is applied first in that state | `fuzz.sh <label> 14 60 [app]` | m424c: 2821 applications, 8 wrong, all 472; with bounds that are applications: 2391, 3 of 472 and 1 of 470. fix472: 0, and the one of 470 |
| the bits: declared again, fields, types made by a call in the supertype's expression | `run.sh <label> bits2` | right; one bit too many on types made by such a call (cost only) |
| what inference keeps with several bounds | `run.sh <label> several` | 472, on m384 too |
| a plain application, three trees alternating | `costab.sh <rounds> <tree> ...` | `logs/costab.log`: with the shortcut `Vector`, `Set`, `Ref` cost what `next` costs, or less |

- Three seeds of `fuzz.jl` end the process while a type is declared. That is plain Julia v1.13.2: `selfsuper.sh`, `logs/selfsuper.log`.
- `logs/costab-1.log` has the shortcut in `within_typevar` alone.

## Reading the logs

- `logs/gates-probefix.log` shows n144 failed. That is the node, csp14c08, which finds no user: the old gate drops `HOME`. The gate of experiments c55c192f passes on the same build: `logs/gates-n144-probefix.log`. `gates.sh` now takes that one.
- `logs/cost-*.log`, the column "Vector{T}" of the nested types reads 0.0 on every build: the loop was compiled away. It measures nothing. Gate n193 measures the application (`logs/n193-*.log`).
- In `prog/cases.jl`, `const_foldable_vec` asserts `:foldable` on a read of a mutable vector. That is the program's false assertion, no defect.
- `prog/cases.jl` was run by m384 and m424 again after its last change; all four logs are of one version.

## Gates (new)

- **n192** `bound_by_parameter`: 12 cases of 465. Fails on m424 and the merge, passes on the probe.
- **n193** `shared_type_walk`: 467. Passes on m384, fails on m424, passes on the probe.
- **n194** `several_bounds`: 472. Fails on f428b3f1cd, passes with `recheck-fix.patch`.
