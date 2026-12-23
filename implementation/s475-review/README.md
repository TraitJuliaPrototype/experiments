# The code review of s475 (E-906 to E-910; findings 552 to 556)

The review: `writeup/reviews/2026-12-23-s475.md` (branch `s475-review` of the design repository). This is the record of its runs.

**Builds** (`env.sh`): `base` julia 377500eb5a; `fix` the stage 8c3d0db29b; `mine` branch `s475-review` a4a4c7869a; `trial` branch
`s475-m510-trial` 47ff1e03ef (m510's c7ca8b0cfd, the stage and `mine`); `m510` c7ca8b0cfd; `vanilla` v1.13.2 45b6d15e34. Library
TraitWorld e5e2a9a. Each log's first line names its build and node.

- **The node csp14c08** was not to be used. Two builds and one round of probes ran there before the scripts refused it. Both heads were
  built again on another node and every probe of `mine` and `trial` was run again. No log here is from csp14c08.
- `fam-mine.log` and `fam-subsets.log` say "+dirty": the first ran on the final binary while the source of the trial lay in the tree;
  the second is the trial, the line of branch `s475-families` (eba06b334f).
- Logs of `mine` before a4a4c7869a: `ih-without`, `ih2-without` (`trial` without a line that turned out not to be needed), `seeds.log` (e106af7ba5).

| ID | Question | Outcome | Logs |
|---|---|---|---|
| E-906 | Does `Base.morespecific` say what the rule's sentence says? A set model computed without Julia's subtyping (`model.jl`), random signatures of 2 and 3 arguments; the corners (`a.jl`); two families of traits (`fam.jl`) | Never both ways, no raise. `trial`, 2 arguments, no lower bounds and no diagonals: 1,785,900 pairs, 192,895 subsets, 78 not ordered: those I read are holes of the model (it has no value of `Vector{Union{}}`, too few nested tuples). With both: 1,424 "the other way", those I read all a diagonal variable with a closed lower bound. Families: ordered by name, 7 of 14 pairs against the sentence | `model-{fix,trial}-*`, `a-*`, `fam-*` |
| E-907 | Cost of one question; the mode bit after a throw, a stack overflow, an interrupt, in a finalizer, in tasks | No exponential growth: 32 sets in an intersection 1.3 ms, 7 nested levels in a union of 16 0.44 ms (`fix`). The bit is never left | `exp-*`, `state-*` |
| E-908 | Insertion, deletion, reflection; a trait that joins a trait at every place, in a session and in images in 8 orders of loading | As the rule says, after finding 554's fix | `refl-*`, `join-*`, `images-*` |
| E-909 | Warm, compiled and wide calls against the oracle and a cold function | see the review; the stage brings no wrong answer; older ones found on the way | `dispatch-*`, `fuzz357-*`, `fuzz368-*`, `cover-*`, `seeds`, `older*`, `places-*`, `plain`, `cost` |
| E-910 | The merge with m510 | all seven gates, m510's `odd.jl` 0 wrong; its fuzz as m510 alone (31 of 32 seeds, the same one wrong) | `gates-seven-*`, `gate-*`, `m510odd-*`, `m510fuzz-*`, `ih*`, `gates-all-trial`, `tests-trial`, `sagc-trial` |

**To run:** the first lines of each script. `node.sh` asks for a node other than csp14c08; `final.sh <part> <build>` is the battery.

**The gates on `trial`** (`gates-all-trial.log`, then `gates-rest-trial.log`; the main checkout's gates, which are newer than this
branch in places). 11 fail there, none by this branch:
- `m2_ambiguity_declared_super`, `n147`: the stage's own copies, which follow the rule, pass (`gate-*-trial.log`).
- `n170` (a newer library's allow list), `n155` (time, 24 processes beside it), `n220` (its child needs `JULIA_PROJECT`): pass alone (`gate-*-trial.log`).
- `n230`, `n235`, `n236` (stage t527), `n231`, `n232` (stage ne10), `n75` (known, 289): fail on `m510` alone too (`gates-newer-m510.log`).
