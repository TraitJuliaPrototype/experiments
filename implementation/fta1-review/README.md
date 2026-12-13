# FT-A1 review: probes of move 1 (the Opus review before the merge)

The probes of [the review of stage FT-A1](../../../writeup/reviews/2026-12-13-fta1.md) (§11), on julia `fta1` cb54270936 and
TraitWorld `fta1` 328d25d. Counts and answers only, no timings: each probe prints one line per run that ends in a count
of stale answers or disagreements.

## How to run

On a compute node, after `source env.sh` (the scripts do it), each probe under the modes of `JULIA_MEMBERSHIP_MOVE1`
given in `MASKS` (11 the stage's default, 7 the present walk in full on the could-join state, 0 the present mechanism):

    tools-local/onnode.sh -c 4 -t 0:45:00 -- bash wt/fta1-review-exp/implementation/fta1-review/jobs.sh <job>
    # or one probe:  MASKS="11 0" bash run.sh <label> <probe.jl> impl|tw [args ...]

`impl` runs in the project `experiments/implementation` (the package `Traits`, the image probes' packages in
`probes/pkgs` on `LOAD_PATH`); `tw` in TraitWorld `wt/fta1-tw`. The depot is `wt/fta1-review-depot`, in front of the
stage's `wt/fta1-depot`, which is only read. Logs: `logs/<probe>-<label>.log`.

| Probe | Question | What it does |
|---|---|---|
| `q1.jl` (pkgs QA, QB, QH, QH2, QM) | 1, 4 | image code at a set validated before or after a method at a closed abstract type; a new member joins (not walked) |
| `q1dbg.jl` | 4 | why QH's code from its image is not live after its load |
| `q2.jl` | 2 | the rule on pairs for a trait declared a member (a candidate, a subtrait's member, a family, a closed abstract member) and at an instance |
| `q3.jl` | 2 | "holds already" and the owner's declaration in either order; the joined sets by type names |
| `q4.jl` | 1 | dispatch's cache after a workload: entries, entries kept at the call's types, guards, fast paths |
| `q5.jl`, `q5i.jl` (pkgs QF, QX, QK, QE) | 1 | a never_member type under a closed abstract type that joins a set, in a session and as images |
| `q5b.jl` | 1 | subtyping at a never_member type: compiled code at the supertype against run-time dispatch |
| `q6.jl` | 5 | a set-in-set membership taken back: the fast path and interferences of the method at the subset |
| `q7.jl` (pkgs QB0, QB2, QHc, QM0, QH3) | 4 | the instance-level fast path set at validation, then a new member not walked |

## Results (2026-12-13; julia fta1 cb54270936, TraitWorld 328d25d; nodes csp14c01/02, load 31 to 60 of 128)

| Probe | 11 | 7 | 0 | Log |
|---|---|---|---|---|
| Q1 o1, o2 | stale 0, 0 | 0, 0 | 0, 0 | `q1-r2.log` (QH's image code not live in any mode: `q1dbg-r3.log`) |
| Q2 sub, family, abstract, instance (default and strict) | caller changed, not told: 8 of 8 | — | — | `q2-r1.log` (controls direct, cand: told) |
| Q3 owner-first / owner-last | accepted / warned | — | — | `q3-r1.log` |
| Q3 names | warned for (Int, OldY); Int <: OldY false | — | — | `q3-r1.log` |
| Q4 load | 3,325 entries, 58 at the call's types, 89 with guards, 172 guards; fast paths 24,512 | — | the same; 24,439 | `q4-r1.log` |
| Q4 files (5 test files) | 4,021, 58, 107, 229; 25,195 | — | 4,020, 58, 105, 227; 25,003 | `q4-r1.log` |
| Q5, Q5i | stale 0 (Memory{Int} is no member: could join 0 agrees with subtyping) | — | stale 0 | `q5-r3.log`, `q5i-r3.log` |
| Q5b memory, callable | disagreements 0, **2** | — | 0, **2** | `q5b-r3.log` |
| Q6 | stale **1** (fast stop off: isambiguous true) | — | stale **1** | `q6-r2.log` |
| Q7 promote, nopromote | stale 0, 0 (the instance fast path not set at validation) | 0, 0 | 0, 0 (set, then cleared by the walk) | `q7-r1.log` |

The current numbers behind the design's claims are in [the evidence](../../../writeup/design/evidence.md).
