# The review of m440: probes (E-865 to E-869)

The review: `writeup/reviews/2026-12-23-m440.md` (branch `m440-review`). Findings 510 to 514.

Builds (`env.sh`), all with TraitWorld 4cdd2d5:
- `next` e3ca681860 (R/wt/m424-julia), `m440` 1730ae0a5e;
- `merge` 619a51ffc1: m368 (0086605708) with m440, no conflict; julia branch `m440-review`;
- `fix`: the merge with `fix-511-514.patch`; julia branch `m440-review-fix`.

| | Program | Question | Log |
|---|---|---|---|
| E-865 | `cases.jl` by `singles.sh`; `bitvec.jl` | the single cases, a process each; the bits of types made at a declaration | `logs/singles-*.log`, `logs/bitvec-*.log` |
| E-866 | `rand.jl` by `rand.sh` | a random history of declarations, memberships and applications against a model | `logs/rand-*.log` |
| E-867 | `fin.jl`; `over.jl` by `over.sh` | what a finalizer sees while fields are made; what a stack overflow leaves on the thread | `logs/fin-*.log`, `logs/over-*.log` |
| E-868 | `cost.jl`, `folds.jl` | the cost of an application by the number of types its fields ask; whether it is folded | `logs/cost-*.log`, `logs/folds-*.log` |
| E-869 | `family.jl` by `family.sh`; `red42.jl`, `edges.jl` | finding 510, from seed 42 of `rand.jl` | `logs/family-*.log`, `logs/edges-*.log` |

- `rand.jl` computes its answers from the declarations and the memberships it wrote. It asks Julia nothing. It differs from `../m440/fuzz.jl`: the order of events is random, and sets with a parameter, sets under sets, families bounded by a set, and bounds by another parameter are in it. It leaves out a family whose bound is a union.
- In `singles-*.log` the rows of `builtin`, `memory`, `shapes` and `contract` (`before_own`) that say WRONG on every build are questions, not defects of the stage. The review says which rows count.
- `over.jl`: the cases `tuple` and `plain` hang on every build, `next` included, also with plain types: an overflow inside `malloc`. That is Julia's own.

## Results

| | `next` | m440 | merge | fix |
|---|---|---|---|---|
| `singles.sh`: rows that count against the build (findings 500, 512 to 514) | 440 itself; 513; 1 of `contract` | 512, 513, 514; 500 | the same | 500 only |
| internal errors of inference: `after` / `after_own` | 0 / 2 | 2 / 2 | 2 / 2 | 0 / 0 |
| `rand.jl`, 60 seeds of 60 steps: right | - | - | 58 (36: finding 498; 42: finding 510) | 58 (the same two) |
| `fin.jl`: finalizers that got `Fi{HT}`, trials | 0 of 5 | 5 of 5 | 5 of 5 | 0 of 5 |
| `over.sh 12`, case `third`: the state left set | 0 of 12 | 2 of 12 | 1 of 12 | 0 of 12 |
| an application, 1 / 153 / 2145 types asked (`cost.jl`) | 60 ns / 62 ns / 54 ns | 210 ns / 49 us / 5.5 ms | 234 ns / 49 us / 5.5 ms | 279 ns / 20 us / 0.26 ms |
| the gates proposed, n215 / n216 / n217 | pass / fail / fail | fail / fail / fail | fail / fail / fail | pass / pass / pass |

- `m440` alone, `rand.jl`: an earlier run of 32 seeds, 30 right (`logs/rand-m440-try.log`). The 2 wrong were a fault of the program at a family with a union, corrected since.
- The cost and fold rows of `fix` were measured on bdfe9113c9, before two small changes: the depth at which 513 looks for the declared type, and an annotation. All other `fix` logs are cbae4ae030.
- `bitvec.jl` ends at its first declaration on the fix: that is 513's error.
- `red42.jl` has no log: it reduced seed 42 of `rand.jl` to finding 510.
- The oracles: `../oracle-runs/m440r-merge/` (all nine), `../oracle-runs/m440r-fix/` (gates, sagc and corpus at cbae4ae030; base, lib, suites and mbuilds at bdfe9113c9).

## How to run

On a compute node (`tools-local/onnode.sh -c 16 -m 60G -t 1:00:00 -- …`), `TREE` a directory of `wt/`:

    TREE=m440r-julia bash singles.sh [case ...]
    TREE=m440r-julia bash rand.sh 1 60 60
    TREE=m440r-julia bash over.sh 12
    TREE=m440r-julia bash run.sh fin cost folds bitvec
    TREE=m440r-julia bash family.sh
    TREE=m440r-julia bash gates.sh          # the gates proposed, n215 to n217

`gates_proposed/` holds the gates n215 (511), n216 (512) and n217 (513). They are not in `../gates/`: they would fail until a fix is in.
