# The review of stage t498: probes (E-876 to E-879)

The review: `writeup/reviews/2026-12-23-t498.md` in the design repository. The gate of its three fixes: `implementation/gates/n221_chains_above.jl`.

**The builds.** Julia `next` 0086605708. Three libraries, named in each log's first line:
- `base`: TraitWorld 4cdd2d5, before the stage;
- `fix`: eae563b, the stage;
- `new`: 136e80d, the stage with the review's correction (branch `t498-review`).

A log is `logs/<script>-<build>[-tag].log`. The tag `-f` is the final source of 136e80d. A log of `new` with no tag, or with `-w`, can come from the correction before its last guards (`_close_family` at kept forms, `implied` at foreign variables). `many.sh` writes its log's first line at the end of the run.

## To run

From the workspace's root, on a compute node (`tools-local/onnode.sh`), in this directory:

    bash jl.sh <base|fix|new> <script> [args]       # one script
    bash many.sh <base|fix|new> <script> <cases>    # 8 seeds side by side
    bash gates.sh <build>                           # the gates and the library's tests
    python3 -I verdicts.py <build> <build>          # compares two runs of verdicts.jl

## The experiments

| ID | Script | Question | Result |
|---|---|---|---|
| E-876 | `prog/erase.jl` | Do random functions at an erasing trait answer as the same methods at a trait that does not erase? | `fix`: 10 of 200 functions differ, all of finding 520's shape. `new`: 5 of 600 (seeds 1, 2, 4, 6 to 8 give 4, seed 5 gives 1), and seed 3 shows 2 before finding 523's hang. Those pass a caller's box, as `box_mixed` does with no chain on `base`. `base`: 5 of 700, with about 4 in 10 definitions raising; seed 3 did not finish. |
| E-877 | `prog/checksig.jl` | Does the check of a fully typed module accept a method that then raises? | 720 definitions, `fix` and `new` alike: 248 accepted and run, 121 refused where a call raises, 253 refused with no raising call found, 94 never called, 4 accepted wrongly. `cs_cases-*-4`: 3 of the 4 are accepted with no chain on `base` too; in the fourth Julia matches the method where `V2<:V1` does not hold. |
| E-878 | `prog/pirates.jl` | Does the pirate rule per argument agree with the product of the unions' members? | 12000 signatures, 0 differ. |
| E-879 | `prog/verdicts.jl` | How do the verdicts change over 480 random signatures in 5 kinds of module? | `logs/verdicts-compare.log` |

## The cases

| Script | Finding |
|---|---|
| `box_above.jl`, `box_mixed.jl` | 520, and what a caller's box does with no chain |
| `family_bound.jl` | 521 |
| `cs_cases.jl` with `cs1.txt` to `cs4.txt` | 522, 524, the rule choice 2, E-877's four |
| `hang3.jl`, `hang4.jl` | 523 |
| `vanilla_hang.jl` | a MethodError's message that does not end in plain Julia v1.13.2 |
| `demo_lost.jl` | the methods of the `demo` session with no check signature, and those with no reason |
| `convert.jl` | the ten `convert` methods added to n86's list |

`logs/oracles-new.md`: the corpus and the gates on 136e80d.
