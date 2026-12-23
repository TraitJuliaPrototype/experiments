# The review of m368: probes (E-850 to E-854)

The review: `writeup/reviews/2026-12-23-m368.md` (branch `m368-review`). Findings 495 to 499.

Builds (`env.sh`), all with TraitWorld 4cdd2d5:
- `next` 89d9f2c4a3, `m368` 8a48c036c7, `m424` e3ca681860;
- `merge` 87b8d30fa7: m424 and m368, julia branch `m368-review`;
- `fix` 36e188a0a2: the merge with `fix-495-497.patch`, julia branch `m368-review-fix`.

The oracle (`prog/oracle.jl`) computes applicability and static parameters from the declared supertypes and the memberships alone. It asks Julia nothing. The order of two methods is `Base.morespecific`'s, asked pair by pair: the oracle checks that dispatch follows the order, not the order itself.

| | Program | Question | Log |
|---|---|---|---|
| E-850 | `prog/types.jl` | subtyping, intersection, identity of types, static parameters, against the oracle | `logs/types-*.log` |
| E-851 | `prog/dispatch.jl` | warm, cold, dynamic and compiled calls through three phases, against the oracle | `logs/dispatch-*.log` |
| E-852 | `prog/plain.jl`, `plain.sh` | plain types: the same answers as vanilla 45b6d15e34 | `logs/plain.log` |
| E-853 | `prog/small.jl`, `t495.jl`, `t497.jl`, `t498.jl`, `t499.jl`, `ttypes.jl`, `conv.jl`, `conv2.jl`, `spec.jl` (`singles.sh`) | the single cases of the findings | `logs/singles-*.log` |
| E-854 | `prog/bounds.jl`; `img/` | m424 with m368: applications whose bound names a set; a package's image against the same program included | `logs/bounds-*.log`, `logs/img-*.log` |

## Results

| | `next` | m368 | merge | fix |
|---|---|---|---|---|
| types, 24,000 trials: wrong static parameters / wrong identities (all worlds; could-join mode) | 1728 / 17; 6347 | 0 / 0; 0 | 0 / 0; 0 | 0 / 0; 0 |
| dispatch, 144 processes of 20 trials: processes that hang / calls made | 77 / 115,236 | 0 / 246,705 | 0 / 246,705 | 0 / 246,705 |
| bounds, 64 processes of 8 trials: processes that die / wrong answers / calls | 61 / 34 / 2688 | 61 / 18 / 2688 | 0 / 33 / 57,344 | 0 / 0 / 57,344 |
| plain types, 3200 pairs and 3200 functions: lines that differ from vanilla | 0 | 0 | 0 | 0 |
| image against included, 224 answers: differing / wrong | 0 / 2 | 0 / 0 | 0 / 0 | 0 / 0 |

- m424 alone, bounds: 606 wrong of 57,344. The processes that die on `next` and m368 are stopped by an illegal instruction; none is on m424 (finding 424's class, by its fix; not traced here).
- The 33 on the merge are all finding 497.
- `types.jl` missed the second half of 497: its values take one type for a variable, so two unlike vectors never met `Vector{T}, Vector{T}`.
- The gates of both stages: `logs/gates.log`. The full oracles: `../oracle-runs/m368r-merge/` (all nine), `../oracle-runs/m368r-fix/` (gates, corpus, lib, base, sagc).
- The gates n207 (495) and n208 (497), now in `../gates/`. They fail on `next`, m368 and the merge, and pass on the fix (`logs/gates-proposed.log`). They are not in `gates/`: they would fail until a fix is in.

## How to run

From the workspace root, on a compute node (`tools-local/onnode.sh -c 32 -m 100G -t 0:40:00 -- …`):

    bash <this>/run.sh <types|dispatch|bounds> <first seed> <per process> <processes> <build>...
    bash <this>/plain.sh 200 16 next m368 merge fix;  bash <this>/singles.sh <build>...;  bash <this>/gates.sh "<gate> ..." <build>...
