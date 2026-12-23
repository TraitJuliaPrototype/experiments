# t527: a type narrowed by today's members (finding 527), and a union in a member's pattern (finding 525)

- Julia: branch `t527`, 21a661647d, off c7ca8b0cfd. Library: branch `t527`, 6704f20, off e5e2a9a.
- The base is c7ca8b0cfd with e5e2a9a. "Base with the new library" is said where it is meant.
- Working spec: compiler §4.8 (a negative is recorded, or it is not folded), §7.6 (closed programs); lowering §3 (`@implement`).
- The rule for both: old code answers after a declaration as fresh code does, and a declaration declares exactly the types
  its pattern names.
- A log's first line names the node, the load and the heads. "c7ca8b0cfd+dirty" in a log of `t527-julia` is the source
  of 21a661647d before its commit; the logs named `-fix` from 12:40 on are of that build. `judge-assert-fix` (12:20) and
  `fuzz-1-400-fix` (12:22) are of an earlier build of the stage.

## Finding 527: the cause and the rule

- `(h.u::Q).v` with `h.u::Union{A,B}` and only `A` in `Q`: inference takes the meet of the two types, which is `A`.
- That `B` is not in `Q` is a negative. `isa` records its negatives, the meet did not. So `@implement Q B` ended no code, and
  the old code read the bits of a `B` as an `A`'s.
- **As built:** what a meet with a set leaves out of a value's type is recorded as an absence in the frame. What
  cannot be recorded stays in the type. In a closed program the memberships are final, and the meet is taken as it is.

| Where the same meet was taken | Now |
|---|---|
| `x::Q`; the field of a new object; an assignment to a typed global; `modifyfield!` and the like; a narrowed value in the optimizer's second inference | `relied_meet` (Compiler/src/typeutils.jl) |
| `invoke` with a signature, or with a method | `meet_relied`, else the result is `Any` |
| a call: a method that takes a part of the argument's type, `g(::Tuple{Q,Int})` at a `Tuple{Union{A,B},Int}` | `matches_relied`, else the call is not resolved |
| codegen's test of an assertion | the test asks the set itself, unless inference narrowed to the meet (`emit_isa`, cgutils.cpp) |
| tuples of unions | position by position; one recorded empty position is enough (`tuple_meet_relied`) |
| `Vector{<:Union{A,B}}` against `Vector{<:Q}` | `jl_meet_could_grow` (subtype.c): the meet of what could join is compared with today's meet. Nothing can be recorded, so the type stays |

Looked at, with no fault of this cause:

- the branches of `isa` (they record already), `convert`, and declared fields and variables (all through an assertion): in `narrow.jl`;
- `typeassert_nothrow` decides by a subtype, not by a meet, and says no where a membership could change that (read);
- SROA prunes no leaf by a set, because `simple_walk_constraint` drops the constraint, as in v1.13.2 (read).

## Finding 525: the cause and the rule

- `@implement` declared one membership per part of a variable's union, wherever the variable stood. In
  `Vector{T} where {T<:Union{AbstractFloat,Int}}` that is `Vector{AbstractFloat}`, not `Vector{Float64}`.
- **As built:** the union is split only where the variable is the whole member (`@implement Q T where {T<:Union{A,B}}`). Inside a
  pattern the variable keeps its bound. Taking a declaration back by deleting its method follows the same rule.

## Before and after

| Program | What | Base | t527 |
|---|---|---|---|
| `narrow.jl` (E-911) | 84 ways to narrow a value by a set, asked before and after the declaration | the process crashes at "two sets" (`narrow-base`); without that one 29 of 83 wrong (`narrow-base-skip`) | 0 of 84 wrong (`narrow-fix`) |
| `crash527.jl` (E-911) | the reported form with a heap field | signal 11 (`crash527-base`) | right (`crash527-fix`) |
| `calls.jl` (E-911) | methods that take part of a tuple or a vector | 12 of 24 wrong (`calls-base`, new library) | 0 wrong (`calls-fix`) |
| `images.sh` (E-913) | the code in a package image, the declaration in the session or in another image, 6 orders | 0 orders right (`images-base`) | 6 right (`images-fix`) |
| `fuzz.sh 1 700` (E-911) | random unions, tuples and containers at random narrowings, old code against fresh code | 70 seeds wrong, 3 crashes (`fuzz-1-700-base`) | 0 wrong, 0 crashes, 17955 questions (`fuzz-1-700-fix`) |
| `predicate.jl` (E-911) | what is recorded and what stays, asked directly | - | 0 of 21 wrong (`predicate-fix`) |
| `union.jl` (E-912) | patterns with a union bound, their members, the refusals, taking back | 32 of 78 wrong (`union-base`) | 0 of 80 (`union-fix`); 0 of 80 on the base with the new library (`union-lib`) |
| `union525.jl` (E-912) | the reported form | `Vector{Float32}` out (`union525-base`) | in (`union525-fix`) |

- `union.jl` got two more rows after its run on the base (type values, see the rule choices), hence 78 and 80.

Gates:

| Gate | Base | t527 |
|---|---|---|
| n230 `typeassert_narrowing` | exit 139 | OK |
| n235 `ghost_in_a_union` | exit 139 | OK |
| n236 `implement_union_bound` | fails with e5e2a9a (`n236_implement_union_bound-oldlib`), OK with the new library (`-base`) | OK |

- The library's new tests (`test/core.jl`): 7 fail and 1 errors with the old library on the base (`core-testfix-libbase`), pass with
  the new one (`core-testfix-libfix`).

### The earlier reviewers' programs (E-915; `earlier/`, from `m510-review`)

They ran beside the oracles, not before them. **Nothing is wrong on t527 and right on the base.**

| Program | Base | t527 |
|---|---|---|
| `user.jl` | 7 of 27 wrong | 0 of 27 |
| `odd.jl` | 0 wrong | 0 wrong |
| `callset.jl` | 5 wrong (finding 540, open) | the same 5 |
| `over.jl` | at most 8 of 32 callers ended by one declaration | the same |
| `fuzz.jl`, 200 seeds, with and without the library's checks of declarations | 200 right | 200 right |

- One seed of `fuzz.jl` prints an internal error of inference (`_compute_sparams`, BoundsError) on both builds. It looks like finding 542;
  I did not run it on v1.13.2.
- **Plain types against v1.13.2**, base and t527: 0 lines differ.
  - `plainmeet.jl`: 3 seeds of 20000 pairs, the meets.
  - `plaininfer.jl` (new): 3 seeds of 1500 pairs, what inference gives at an assertion, an `invoke`, a call and a new object. In seed 1, 645 of
    the 1500 pairs are disjoint, so the rest test a meet that is not empty.

## Cost (E-914; `load.sh`, `logs/load-base.log`, `logs/load-fix.log`; one run each)

| | Base | t527 |
|---|---|---|
| `using TraitWorld`, G instructions | 1.654 | 1.657 |
| `using TraitDifferentialEquations` (it loads the checkout `TraitWorld`, not this branch) | 3.774 | 3.771 |
| the invalidation log of the two, entries | 103; 3170 | 103; 3124 |
| absence edges after the two | 37; 46 | 37; 46 |
| sys.so, bytes | 229496720 | 229523944 |
| sysfacts.so, bytes | 319449248 | 319450800 |
| inference of a function with plain assertions, M instructions | 13.424 | 13.344 |
| inference of a function with assertions at sets | 8.203 | 9.735 (+19 %) |

- No run-time measurement was made. A type that stays wide costs speed at that site.
- **Types that got wider** (`rtypes-base.log`, `rtypes-fix.log`): four rows of the table differ, all with the union inside a container or a type value.
  - `Union{Vector{A},Vector{N}}::Vector{<:Q}`, `Union{Vector{Int},Vector{A}}::Vector{<:Q}`, `Vector{<:Union{A,N}}::Vector{<:Q}`, `Union{Type{A},Type{N}}::Type{<:Q}`
    keep the declared type; `invoke` there gives `Any`.
  - `Union{Nothing,A}::Q` still gives `A`, and `Union{Nothing,Vector{A}}::Vector{<:Q}` still gives `Vector{A}`.

## Oracles (`../oracle-runs/t527/`, all three heads committed; experiments 12d6957d)

No line outside the known failures.

| Suite | Verdict |
|---|---|
| corpus | 222 of 273 pass, 51 known |
| gates | 228 pass, 1 fails: n75 (289) |
| lib | 25 of 26 files pass, 1 fails: `declsigs.jl` (309) |
| suites | the ODE library and the forks pass; the network port fails in `diffusion_test.jl` and `inhomogeneous_test.jl` (E-373) |
| mbuilds | 4 programs, 0 errors, outputs equal |
| base | subtype, core, worlds, inline and inference pass; `ambiguous` fails (304) |
| scan | 4 sites, known (301, E-615) |
| record | 708 lines, known (299, 308, T-207, T-208); the code of package images is not read |
| sagc | 11 files, 0 findings |

- `mbuilds` reads the checkout `TraitWorld`, not this branch: it tests the Julia change only.

## Findings

- **527: fixed.** Wrong value, crash.
- **525: fixed.** Wrong value.
- **557: fixed. Crash.** A singleton asserted to be in `Union{Q,A}` and then read as an `A` ends the code generator with signal 11, on the base too
  (`ghost-base.log`). Plain Julia throws a TypeError (`ghostplain-vanilla.log`). The fix for 527 leaves more such unions, so it is in this stage: `convert_julia_type`
  (codegen.cpp). Gate n235.
- **558: fixed. A right declaration was refused.** `@implement Q B` failed with "infers its result as Union{A, B}, outside the declared Q". The library judged the new
  inference in the world before the declaration. On the base through a plain call (`judge-call-base-m391r-tw.log`); the edges of 527 made it
  common. The fix is one line in `src/checkinstance.jl`, outside the `@implement` code.
- **559: fixed. Wrong value; the cause of 527.** A call keeps its methods when a membership only makes one method's part of the argument type larger. Its edge names the
  methods, and `replay_matched_before` (gf.c) takes a method that matched before as unchanged. Old code went on to the fallback (`calls-base.log`).
- **560: recorded. Cost only.** Absences are recorded between types, not between the parameters of containers. So the four rows above lose their narrowing. An absence
  of `N` in `Q` would do for `Vector{N}` in `Vector{<:Q}`.
- Read, not run: the check of a closed build's result (`closed_modular_result`, abstractinterpretation.jl) takes the same kind of meet. In a closed program it is final.

## Rule choices (mine)

- What cannot be recorded stays wide at an assertion, and gives `Any` at an `invoke` and an unresolved call.
- An assertion's test at run time asks the set itself where inference did not rely on the meet.
- A pattern with a union bound now also takes the union itself: `Vector{Union{Float64,Int}}` is in `Q` by `Vector{T} where {T<:Union{AbstractFloat,Int}}`.
- `@implement Q Type{T} where {T<:Union{A,B}}` is refused with an error. Before, the split accepted it where the parts were concrete. A type value joins only by its
  name, so the rule is the one that already refuses `Type{T} where {T<:AbstractFloat}`.
- `@implement P{T} T where {T<:Union{…}}` with an abstract part throws an ArgumentError: it would name one set per subtype, which no membership says.

## What the two findings say about the design

- **No rule of the design is wrong.** 525 broke the library's own rule. 527 broke §4.8.
- **An edge per absence held.** The two loads have as many absence edges as before. Its limit is 560.
- **The weak point is where §4.8 is enforced.** `tmeet` and `typeintersect` answer by today's members and say nothing of it. Each caller must remember to record. That
  is why one fault stood at assertions, stores, `invoke`, calls and codegen at once, after `isa` had been repaired.
- **Proposal, not built:** make the recording meet the only one inference can call with a set; the raw meet then needs a name that says it is of this world.
  A new caller would be right by default. Until then a new use of the raw meet can bring 527 back, and no tool finds it.

## Not tried

- Threads that declare while old code runs.
- A trimmed build of a program with these forms, beyond the oracles' four programs and with the new library.
- The full suites on a second run; every cost is one run.
- `modifyfield!` on pointers and atomic memory beyond the programs in `narrow.jl`.

## How to run

- From the workspace: `tools-local/onnode.sh -- bash <this directory>/run1.sh narrow.jl`. For the base: `TREE=wt/m510r-julia LIB=wt/m391r-tw` before it.
- The gates: `run1.sh ../gates/n230_typeassert_narrowing.jl`. The others: `images.sh`, `fuzz.sh <from> <to>`, `load.sh`, `earlier/run.sh`, with the same variables.
