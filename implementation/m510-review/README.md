# m510-review: the review of stage m510 (E-893 to E-897)

The review: `writeup/reviews/2026-12-23-m510.md`. Findings 539 to 543, gate `n229_instance_bounds_scope.jl`.

- **Trees.** `next` 377500eb5a (`wt/m391r-julia`), `m510` dc97afb3f2 (`wt/m510-julia`), `merge` 95f2ce2087 (the two merged) and `fix` 79e36785d9
  (the merge with the fix of 541 and 539; both in `wt/m510r-julia`, one after the other). A log's name ends in the label. The head c7ca8b0cfd adds an annotation for the static check alone.
- A log with `95f2ce2087+dirty` in its header is the fix before its commit; the source is 79e36785d9's.
- TraitWorld e5e2a9a, read only (`wt/m391r-tw`). All on compute nodes, standby.

## How to run

From the workspace, through `tools-local/onnode.sh`:

    TREE=<tree under wt/> [LABEL=<label>] [T=<threads>] run1.sh <program>.jl
    TREE=<tree> [P=fuzz|conc] [NODECL=1] [PAR=n] fuzz.sh <first seed> <last seed> <steps>
    TREE=<tree> images.sh;   load.sh <tree> <tree>

`builder/` holds copies of m510's programs, with this directory's `common.sh`.

## Results

| Program | Question | `next` | m510 | merge | fix |
|---|---|---|---|---|---|
| `fuzz.jl` 1 to 200 | random signatures, callers and memberships: old code against new, a copy and a run-time call | 54 of 60 right | 58 of 60 | 191 right, 9 wrong (540) | 191 right, 9 wrong (the same seeds) |
| the same, `NODECL=1` | the callers' arguments without declared types | 128 of 150 | 150 of 150 | | 200 of 200 |
| `odd.jl` | edge shapes of the rules | 6 wrong | | 3 wrong (539) | 0 wrong |
| `over.jl` | callers of 32 that an unrelated membership ends | 0 | 7 to 8 | 7 to 8 (541) | 0 |
| `callset.jl` | the call's type holds the set | 7 wrong | | 5 wrong (540) | 5 wrong |
| `images.sh` | sets that the image itself defines, 21 orders | | 21 right | 21 right | 21 right |
| `conc.jl`, 8 threads | tasks compile and ask while another declares | 0 of 12 right | 12 of 12 | 12 of 12 | 12 of 12 |
| `fin.jl` | finalizers, overflows, tasks and interrupts in a meet | | wrong 0 | | wrong 0 |
| `user.jl` | 27 programs around 527 | 7 wrong | 7 wrong | | 7 wrong; 0 with the trial of its fix |
| `crash527.jl` | 527 with a `String` field | signal 11 | signal 11 | | |
| `ends.jl` 20 sets | the chain of sets, past the old cap of 16 | wrong | | | right |
| `union525.jl` | `Q Vector{T} where T<:Union{AbstractFloat,Int}` | `Vector{Float64}` is out | | | the same |

- `odd.jl` for m510 alone: `logs/odd-m510.log`. The builder's programs on the merge and the fix: `builder/logs/`.
- `ambig.jl`: `detect_ambiguities` reports the pair `f(::Type{T}, ::Fi{T})`, `f(::Type{HT}, ::Any)` before `HT` is in the set and after it alike.
- `trial527.jl <program>` runs a program with a trial of the fix of 527, made in the session; `gates_proposed/n230_typeassert_narrowing.jl` is its gate. It fails on `next` and m510 and passes with the trial (`logs/trial527-n230_trial.jl-trial-fix.log`).

**Plain types** (`plainmeet.jl`, m510 against v1.13.2, 3 seeds of 20000 random pairs): 0 lines differ in the meet, `<:` and `morespecific`.
`plainva.jl`: an internal error of inference that v1.13.2 has as well (542).

**Cost** (`cost.jl`, one node, two runs each; ns)

| | `next` | m510 | fix |
|---|---|---|---|
| `Vector{HT} <: PB`, a set with a bounded parameter | 310 to 316 | 540 | 498 to 500 |
| `Matrix{HT} <: Q`, a family | 248 to 256 | 260 to 263 | 261 to 262 |
| `HT <: Q` | 68 to 69 | 75 | 72 |
| a dispatch at the set | 290 | 378 to 381 | 376 to 378 |

(The dispatch is over `Vector{HT}` and `Vector{Int}` at `g(::PB)`.) The loop of `===` over a `Vector{Any}` reads 0.56 to 0.89 ns in each tree.
`eqcode.jl` shows that this is the address: the machine code is the same in all three, and copies of the function differ in the same way.

**Load** (`load.sh`, `logs/load-*.log`): `using TraitWorld` 1.626 G instructions on `next`, 1.654 with the stage and the fix; `using TraitDifferentialEquations` 3.742 and 3.770.
The invalidation log is as long on both: 103 entries and 3170.

**A chain of sets** (`ends.jl`; the member at its foot, s): 0.31 at 10 sets on both; 1.9 and 2.0 at 20; 7.7 and 9.0 at 30; 23 and 32 at 40 (`next` and fix). `next` stops at 16 and answers wrong from there.
