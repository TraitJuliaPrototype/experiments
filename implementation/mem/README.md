# mem: a build counts its members from inferred code (E-989)

The defect is finding 955. The design: [`writeup/plans/2026-12-25-members-counted.md`](../../../writeup/plans/2026-12-25-members-counted.md). The probes it begins from: [`../kept-review/`](../kept-review/) (branch `keep-review`), section 4 of the review.

**Builds of part 1:** julia `next` f62ad2edb9 (`wt/ends-julia`), TraitWorld `unified` 1a8859d, experiments `main` ec254424. None is changed: the trial is laid into the running compiler (`trial.jl`). Every log's first line names its builds.

# Part 1: what could show the rule wrong

## 1. What decides, written before the first run

The trial reads the evidence from each frame's typed code after inference and before the first pass that uses the count (inlining). `MEM` selects what a build or a check then counts from:

| `MEM` | The members are counted from |
|---|---|
| `base` | the optimised code, as today. The trial only counts frames, rounds and time |
| `union` | the optimised code, and the inferred code of every answer the program's code uses |
| `pre` | the inferred code of every answer the program's code uses, and nothing else: the decided rule |
| `all` | the inferred code of every frame inferred, used or not: what a note that is not carried by its answer would give |
| `live` | as `all`, and a member counts from the moment its frame is inferred, not from the end of the round |

| # | Question | The result that changes the design |
|---|---|---|
| 1 | Programs that build today and are refused under `pre` | One that is refused for a member that no run can make: the rule needs an exception, or a finer note. Three or more of all the programs: the rule is wrong |
| 2 | Binary size under `pre` against `base` | More than +3 % in any program |
| 3 | A member that `base` counts and `pre` does not | Each is a place the rule does not read. One that is not explained: the rule is not complete, and (b) may not replace today's reading |
| 4 | A member that `pre` counts and `base` does not, in a port's program | Read by hand. One that a run can make is 955 in a real port. More than 10 % more members of a set at which a call is split: the note needs to be finer than the instance |
| 5 | `all` against `pre` | Where equal, a build needs no carried note; only a kept answer does |
| 6 | Rounds and the time of the first check, `live` against `base` | At least a third fewer rounds, or 20 % less time: the architecture review takes it up. Below that, the rounds are no reason for (b) |
| 7 | The generator, 480 programs, `pre` | More than 0 programs that differ from their session |
| 8 | Shapes outside the generator: a branch dead by the count, a constant's frame, Base's code, an object in the image, a task, a finalizer, `@cfunction`, `invoke`, exceptions, the atomic stores | A binary that dies or answers wrongly under `pre`: the rule as decided does not hold there |

*Nothing above this line is changed after the first run.*
