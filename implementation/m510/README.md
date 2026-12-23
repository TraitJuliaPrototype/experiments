# m510: compiled code that keeps "no membership holds" (findings 510 and 501)

Julia: branch `m510`, off cbae4ae030 (`m440-review-fix`). The library is unchanged (TraitWorld 4cdd2d5).
Baseline: the build of cbae4ae030 (`wt/m440r-julia2`). The working spec: compiler §4.8, §5.5, §5.6.

## The cause

- A folded "`S` is not in `X`" has an edge: a missing-method backedge at the signature of the membership's method,
  `Core.implements(::Type{X}, ::Type{S})`. A membership ends it when its method is inserted.
- **510.** The method of a family `Q Vector{T} where T<:R` is inserted with the family. It meets the edge of
  "`Vector{HT}` is not in `Q`" only from `R HT` on. `R HT` inserts only its own method, at `R`. The walk that follows a
  membership into the families bounded by its set (§5.5) replayed the methods at sets, and no membership's method.
  - Asked directly (`cause.jl`, `logs/cause-base.log`): after `R HT` the missing method is there and the old code stays.
    Declaring the family again drops it.
  - At an image's load an image's own memberships had the same gap: their methods are inserted before they are in force.
- **501, 502.** The meet of a method's signature with a call's was computed by an application that asks the bounds:
  `Tuple{Type{T},Fi{T}} where T` with `Tuple{Type{HT},Any}` was empty while `HT` was not in `Q`, unless `Fi{HT}` was
  already in the type cache. Inference dropped the method, with no edge.

## The rule, and where it is

| Rule | Code |
|---|---|
| A membership ends the absences of its own pattern and of every pattern it changes through a bound, at any depth. At an image's activation, for each membership walked | `membership_end_absences`, called in `membership_dispatch_walk_core` (gf.c) |
| The patterns it changes: a set in a variable's bound, as before; a set at a covariant place (`Q Tuple{R}`); a bound of the set's own parameter (`PB{T} Vector{T}`, `PB{E<:R}`). However many sets are above it (the walk stopped at 16, the step for the order at 64) | `membership_bounded_patterns`, `membership_superset_sets`, `membership_removal_unorder` (gf.c) |
| The membership's method of a tuple that is not concrete takes the tuples under it, as an abstract type's does | `membership_method_sig` (datatype.c) |
| **A meet rests on no membership.** A type made in a meet asks no bound at a set. So the meet is the same before and after, cached or not. One rule answers 501 and 502; it needs no edge | `meet_substitute` (subtype.c), with m440's bit for the types of fields |
| "It holds" records the memberships at the bounds too (finding 526) | `jl_membership_entries_for` (subtype.c) |
| An entry leads to a set only where the bounds of that set's parameter hold: the type cache can have `PB{HT}` though `HT` is not in `R` | `jl_instance_holds` (jltypes.c), asked in subtype.c |
| Codegen's `isa` and `===` are decided by no meet at a set that a membership could change (finding 528) | `emit_isa` (cgutils.cpp), `emit_f_is` (codegen.cpp) |

The diff: 7 files changed, 124 insertions(+), 30 deletions(-) (cbae4ae030 to dc97afb3f2).

## Before and after

| Program | What | cbae4ae030 | m510 |
|---|---|---|---|
| `cases.sh` (E-881) | 25 histories of declarations; 27 ways to ask by `<:`, `isa`, an application, a match, and 12 meets; by old, new and late callers, in older worlds, with the last membership taken back and declared again | 578 runs right, 397 wrong, 90 of them crashed (a process per history and way; `logs/cases-base-each.log`) | 24 histories right, 1 wrong (finding 529) (a process per history; `logs/cases-fix.log`) |
| `images.sh` (E-882) | the callers, the family and the element's membership in package images or the session, 24 orders, sets that join sets among them | 4 right, 20 wrong, 15 of them signal 4 (`logs/images-base.log`) | 24 right (`logs/images-fix.log`) |
| `rand.sh` (E-883) | random histories against a model: the reviewer's program (E-866) with questions, nested families, sets with a bounded parameter, two parameters | seeds 1 to 28: 9 right, 19 wrong (`logs/rand-base.log`) | seeds 1 to 200: 200 right, no stack overflow (`logs/rand-fix.log`) |
| `tests.jl` (E-885) | type tests that codegen decides by a meet | 2 of 10 right (`logs/tests-base.log`) | 8 of 10 (`logs/tests-fix.log`); the two left are finding 527 |
| `positive.jl` (E-885) | "it holds" after the element's membership ends, and before it | wrong (`logs/positive-base.log`) | right (`logs/positive-fix.log`) |
| `order.jl` (E-885) | finding 495's order where the set joins as a derived pattern | the order right, `isa` wrong (`logs/order-base.log`) | right (`logs/order-fix.log`) |

- The history left wrong in `cases-fix.log`, "a tuple of members", is finding 529. The baseline and new code have it too.
- `rand.jl` skips a declaration that ends with "unhandled TypeVar" (finding 498, another stage's).

## The cost at a load (E-884)

Instructions of a process that loads the package from its image (perf stat, 5 runs, one thread; both trees side by side on csp14c03,
load 45; `logs/load-base.log`, `logs/load-fix.log`). The library is TraitWorld 4cdd2d5; the ODE port loads the workspace's TraitWorld.

| | cbae4ae030 | m510 | |
|---|---|---|---|
| `using TraitWorld` | 1.630 G | 1.653 G | +1.4 % |
| `using TraitDifferentialEquations` | 3.748 G | 3.773 G | +0.7 % |

- One membership declared in a session with the ODE port loaded, whose set bounds a family: 49.8 ms and 50.8 ms, one run each. It
  includes the macro's expansion and compilation.
- The step first ran at an image's activation for every membership: +3.6 % and +1.4 % (the build 68821e3247; its log was written over). It is needed only for a pattern at a
  set: the others' methods ended their absences when they were inserted.

## Findings

- **510** fixed. **501, 502** fixed, by one rule.
- **525** (library, open): `@implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}` declares `Vector{AbstractFloat}` and
  `Vector{Int}`, not `Vector{T}` for each `T` under the union. `Vector{Float64} <: Q` is false, without a message
  (`union.jl`, `logs/union-base.log`). `cases.jl` declares its union bound with the runtime's own call.
- **526** fixed: a folded "it holds" through a family recorded the family's membership only, not the element's. After
  `delete_membership(R, HT)`, or in an older world, compiled code still said `Vector{HT} <: Q`. On the baseline too.
- **527** (open): inference narrows a `typeassert` by this world's meet, with no edge. `x::Union{I1,I2}` with `x` of the set `Q` is typed
  `I1` while `I2` is no member; after `Q I2` the compiled code raises a TypeError (`tests.jl`, on the baseline too). Codegen's test keeps the
  same meet, so the code is stale, not unsafe: the two must change together. Proposal: `typeassert`'s type is the meet in the
  "could join" mode wherever `negative_fold_blocked` holds. It widens types in trait code, so it needs a measurement.
- **528** fixed: codegen decided `isa` by the meet, and `===` of two types that do not meet as `false`, though a
  membership could change both: `(y, 1) isa Tuple{Q,Int}` with `y::Union{I1,I2}`, `x === y` with `x::Q`. No edge, stale for good.
- **529** (open): the meet of `Tuple` and a set that only narrower tuples are in is empty: `Q Tuple{R}`, then `gq(x::Q)` with the
  method `gq(::Tuple)` is a MethodError, in new code too (`cases.jl`, "a tuple of members", the way "query").

## Rule choices

- (mine) A meet rests on no membership, rather than an edge for each bound that failed in it. Users see no change but the right
  answer. `typeintersect(Tuple{Type{HT},Any}, Tuple{Type{T},Fi{T}} where T)` is `Tuple{Type{HT},Fi{HT}}` though no value is in it yet.
- (mine) Only the applications in the entry's own instance are asked, not those inside the values of its variables: a value
  is a type in its own right. (Asking them again ended in a stack overflow at a type whose field names itself: seed 8.)
- (mine) An order step for derived sets was tried and left out: the baseline was right in 24 histories of that shape
  (`derived.jl`, `logs/derived-base.log`).
- Left alone: inference does not fold an absence where a set-bounded pattern is on the way (`jl_membership_final`). With the walk
  as it is now it could; that would be more folding, not a repair.

## The oracles

The full oracles on julia dc97afb3f2, TraitWorld 4cdd2d5, experiments 1d2561cd, three jobs (`../oracle-runs/m510-full/summary.md`): `mbuilds` and
`sagc` PASS; `corpus`, `gates`, `lib`, `suites`, `base`, `scan`, `record` KNOWN, no item that no exception names. They ran before the
merge of m391, m494, t498 and finding 493 into `next` (377500eb5a) was in this branch: not run on the merge. `mbuilds` reads the
workspace's TraitWorld.

## Gates

`n223_absence_through_bounds.jl` (a session), `n224_absence_images.jl` (package images). Both fail on cbae4ae030.

## Not checked

- Memberships declared by several threads at once.
- A family over more than two parameters, or bounded by an intersection (`All{X,Y}`).
- The speed of compiled code. The loads of TraitTables and TraitMakie.

## How to run

On a compute node (`tools-local/onnode.sh -c 16 -- …`), from any directory; `TREE` names the Julia tree under `wt/`:

    TREE=m440r-julia2 cases.sh each        # the baseline: a process per history and way, since a crash hides the rest
    cases.sh; images.sh; rand.sh 1 200 80  # m510-julia
    run1.sh <program>.jl                   # cause, tests, positive, order
    load.sh                                # both trees side by side

The scripts leave their temporary files in `wt/m510-tmp/`. IDs: E-881 to E-885, findings 525 to 529, gates n223 and n224 used; C-235 and
C-236 not used.
