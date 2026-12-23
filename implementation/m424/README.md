# m424: an answer about an open set that inference folds is kept with an edge to what can change it (findings 424, 426)

- **Build:** julia `m424` f428b3f1cd: the stage's first part (751b8964a9), `next` 89d9f2c4a3 merged in, and the second part (findings 465, 467, 468, 469 of the review `writeup/reviews/2026-12-23-m424.md`). TraitWorld f09d0c3. `src/gf.c` and `src/toplevel.c` have no change of this stage.
- **Baselines:** the tables' `*-next.log` are of `next` 91711cfeda with TraitWorld fcf25c3; the costs are against `next` 89d9f2c4a3 (`wt/w352c-julia`).
- **State:** built, except 426; gates n180 to n183, n192, n193; the full matrix on the merged commit (below); the second part is not reviewed; not merged.
- **Which build a log is of:** its first line.

## The defect

`struct Foo{T<:Q} end; make(x::HT) = Foo{HT}`, compiled while `HT` is no member of the trait `Q`. Inference evaluated the application, saw it throw and folded it to a raise, with no record that the answer rests on a membership. The membership is then added:
- the caller is not compiled again, and runs into the place after a call "that never returns": "Unreachable reached", signal 4;
- the runtime has a defect of its own: the type cache holds `Foo{HT}` from the first application on, so after the membership has ended the application still succeeds.

## The rule and the fix

**Each application asks its bounds at open sets, in its world; what inference folds from the answers has their edges.**

1. **The runtime notes the questions** (`src/jltypes.c`). `jl_apply_type_noted` applies the type for inference and returns, beside the answer, each question about a set that a bound asked: `a`, `b`, whether `a <: b`. The check of the bounds is the runtime's own, so nested, lower, dependent and several bounds, aliases and partial applications need no code of their own.
2. **Inference keeps the edges** (`tfuncs.jl`, `noted_apply_type`). A raise is folded with the failed bound's absence, a type with the memberships of the met bounds: the same two functions as `isa`. An answer whose edge cannot be recorded is left to the run. In a semi-concrete evaluation the edge goes to the frame that asked.
3. **Effects** (`apply_type_nothrow`, `builtin_effects`). An application that can ask a set is not proved without its edge, and is not consistent where it may throw.
4. **At run time a type in the cache is asked again** (`jl_apply_type_asking`), if an application in it can ask a set.
5. **A type keeps that question's answer in two bits** (`jltypes.c`, `memoize_bounds`), computed where the type is made:
   - `applies_open_bounds`: a bound in it, or in a supertype of its declaration, names a set; or it names a set and has the second bit;
   - `applies_param_bounds`: such a bound is another parameter, or a lower bound. `Col{E,V<:AbstractVector{<:E}}` names no set, but `Col{Q,V}` asks `Q` (465).
6. **A type made before its declaration has its supertype** (`Foo <: AbstractFoo{Foo}`) takes both bits, as what the supertype asks is not known. `_setsuper!` then settles those that the supertype names, from none up (`jl_add_super_bounds`). One it cannot find keeps a bit too many, never one too few.
7. **An evaluation at compile time that asked a membership is not used** (`evaluate_total`; 443, 468). `subtype.c` counts, in the one function where it reads the world of a membership, what an evaluation asks (`in_pure_callback`; inference that starts inside it clears that flag).
   - What inference folded in the evaluated code has its edges there; so have the methods it calls. Dispatch asks at a first call only, so an evaluation that asked is run once more, and its second count decides.
   - A discarded evaluation is followed by constant propagation, which has the edges.
8. **A closed build folds every answer:** its memberships are final.

## Before and after

Each condition is a process of its own. The caller is compiled with no membership, and asked again after: the membership; in the old world; the membership ended; a new caller compiled then; the membership again. `plain` is the call, `try` the call inside a `try`.

| probe | `next` | the fix |
|---|---|---|
| E-790, `table.sh`: 29 conditions × 2 (`logs/table-*.log`) | 0 of 58 right; all but `dynamic` crash | 58 of 58 right |
| E-791, `pattern.sh`: 44 other places (`logs/pattern-*.log`) | 30 right, 14 wrong (4 crashes, 10 wrong values) | 39 right, 5 wrong: the generators (426) |
| E-815, the review's 84 cases (`../m424-review/logs/cases-*.log`) | 23 right | 81 right; the 3 others are finding 470 |
| E-795, `bits.jl`: the two bits of 83131 types against their declarations; 10 types named in their own supertype, applied (`logs/bits-fix.log`) | no such bits | none missing; all right |
| E-820, the review's images, 12 rows (`../m424-review/logs/images-*.log`) | 0 right | 12 right |
| E-792, `images.sh`: the caller in a package's image; the membership in the session, in an image before it, after it, ended (`logs/images-*.log`) | 3 of 5 crash, `ended` wrong | 5 of 5 right |
| E-792, `trimmed.sh`: the program trimmed (`logs/trimmed-*.log`) | as the session; 0 errors, 2 warnings | the same |
| gate n180, the crash and the wrong value inside `try` | fails, signal 4 | passes |
| gates n182, n183 (`logs/n182*`, `n183*`) | not run | pass |
| gates n192 (465), n193 (467), the review's | n192 fails, n193 passes | pass |
| gate n181, the conditions, 11 places of the pattern, the images | fails all but `image, none` | passes |

- **The conditions:** direct, constructor, `typeof(x)`, static parameter, bound `Vector{<:Q}`, `Tuple{Q,Int}`, `Union{Q,Int}`, a union as the parameter, lower bound, several parameters, a bound that names an earlier parameter (free or a set), partial application, a `UnionAll` as the parameter, alias, alias's body, `Vararg` alias, `NTuple`, the supertype's bound, splat, split union, a callee with constant type or head, `:foldable`, semi-concrete evaluation, inlined, `new` after it, dynamic, generated code.
- **Code compiled for an older world** after the membership was added or ended has that world's answer (`old.jl`, `logs/old-fix.log`).
- **What is folded** (`logs/bodies-fix.log`): with no member 21 of 29 bodies are the raise and 8 are left to the run; on `next` 27 are the raise, with no edge. With a member 27 are the constant and 2 are left to the run; on `next` 20, 2, and 7 still the raise.

## The pattern: who else answers about a set by itself

`pattern.jl` probes 44 places. Wrong on `next`:

| place | what happened | now |
|---|---|---|
| `fieldtype(B{HT}, 1)` | crash | right, by the application |
| a split union, `B{typeof(y)}()` | the member's branch gave **`B{Int64}()`** silently | right, by the application |
| `invoke` outside its signature, by types and by method (441) | crash | the raise rests on one argument's absence, or is left to the run |
| `(x, 1)::Tuple{Q,Int}` (441) | crash | the meet of a partly constant tuple goes the way of other types |
| `typeintersect`, `typejoin`, `<:` on types inside a constant tuple or `NamedTuple` (443) | wrong value: evaluated while compiling | the evaluation asked, and is not used |
| a generator: 5 cases (426) | wrong value | **not fixed**, below |

A row is right where the old caller answers as one compiled afresh. Right on `next` and on the fix: `isa`, `typeassert`, return type, field, global, `Vector` and `Memory` stores, `new`, `applicable`, `hasmethod`, `which`, varargs, opaque closures, `typejoin`, `promote_typejoin`, `convert` (but see 442).

Read, not probed: the optimizer's own `⊑` queries that keep no record (deviation C-51, open).

## 426: a generator asks a membership

`@generated h(x) = x <: Q` keeps its first answer. The means do not carry it with little code. It would take:
- a recorder in `subtype.c`, where a membership is consulted, for as long as the generator runs, per task (a generator can yield);
- the noted pairs as edges of the generated code. The place exists: a generator may return a `CodeInfo` with edges;
- the edges of the generator's **own** code. In `genspecialized` the question is folded in a callee, `k(::Type{T}) where T = T <: Q`, so nothing is asked when the generator runs. These have to be collected through its call graph.

The alternative rule: **a generator must not ask a membership**. It is refused where it does, as a generator that calls `eval` is, and the question goes into the generated code, which has the edge (condition `generatedcode`). My proposal is the rule: it is sound, and Julia already says that a generator may only see methods defined before it. It has the same limit at a folded callee, so a refusal needs the callee's edges looked at once, when the generator is compiled.

## 468 and 469: the count, not the walk

The first part looked for a set in the constants before an evaluation: it missed one behind a `TypeName` or below depth 4, and was slow on large tables. The count replaces it: 24 lines in place of 21, and no limit of depth or kind.

**What it loses** (`logs/evals.log`; `evals.patch` runs each evaluation twice and prints both counts):

| | evaluations that return | asked at the first run | at the second: lost |
|---|---|---|---|
| Base's own build | 145471 | 98 | 0 |
| the library's precompile and load | 1751 | 17 | 0 |
| the tests of TraitDifferentialEquations | 19010 | 228 | 7, all constructors of trait-bound types |

- Without the second run, 98 of Base's evaluations would be lost or kept by the order of compilation (`diff_names`, `ord`).
- Base's row is transcribed: the next build overwrote its log.
- Evaluations that throw are not in these counts.

**The limit:** code that asserts `:foldable` and hides a call from inference (`inferencebarrier(k)(x)`) keeps its answer, as it does in plain Julia after a new method (`fold.jl`, column 5, `logs/fold-fix.log`; plain Julia: `logs/fold-vanilla.log`). `isa`, a type assertion, an application and a loop hidden the same way are right (columns 1 to 4).

## Costs (E-794, E-797)

One node, alternating runs; `next` 89d9f2c4a3 against f428b3f1cd.

| | `next` | the fix | log |
|---|---|---|---|
| inference of 20 plain functions, least of a round | 22.71 to 23.04 ms | 22.56 to 22.97 ms | `logs/cost.log` |
| a plain application at run time: `Vector` | 73 ns, 1215 instructions | 83 to 90 ns, 1307 | `cost.log`, `instr.log` |
| `Pl{T<:Real}` | 65 to 67 ns, 1133 | 78 to 80 ns, 1264 | |
| `Dict` | 34 ns, 641 | 38 to 52 ns, 784 | |
| at a bound that names a set | 111 to 115 ns | 218 to 222 ns | `cost.log` |
| `Vector{T}`, `T` a `NamedTuple` of 200 fields | 79.5 ns | 87.8 ns (1195 before the bits) | `../m424-review/logs/cost-{w352c,m424b,m424}.log` |
| `Vector{T}`, `T` of 26 levels and 2^26 paths | under the gate's 100 ms | under it (289.6 ms before the bits) | gate n193 |
| 100 calls given 50 × 50 × 50 strings, inferred | 0.56 ms | 0.61 ms (337 before) | the review's `cost-*` |
| 100 calls given a tree of 16 levels | 2.95 ms | 4.54 ms, one run | the same |
| the library: precompile and load | 10.2 to 10.9 s | 10.4 to 10.8 s | `logs/load.log` |
| the library: load, least of 7 | 0.173 to 0.176 s | 0.168 to 0.176 s | `logs/load.log` |

- **Code whose types are known pays nothing:** the application is a constant.
- **A plain application made at run time still pays 4 to 18 ns** (finding 471, recorded as a tension by the review). The brief's "plain code pays nothing" does not hold there.

## The oracles

The full matrix on f428b3f1cd with TraitWorld f09d0c3, the gates n180 to n183, n192 and n193 among its gates (`oracles-merged/summary.md`): **no FAIL**; every verdict is PASS or known.

| oracle | verdict |
|---|---|
| corpus | known: 189 of 206 pass, 17 expected failures of deviation rows |
| gates | known: 199 passed, 1 failed (`n75`, issue 289) |
| lib, suites | known (309, E-373): 25 of 26 files; the TDE suite passes |
| mbuilds | PASS: 0 errors, output equal in every program |
| base | known (304): `Compiler/inference` 1846, 10, 1856 and `Compiler/inline` 358, 4, 362, the counts of `next` (`../oracle-runs/merge-w352-m1/verdicts.txt`) |
| scan | known (301, E-615) |
| record | known (299, 308, T-207, T-208) |
| sagc | PASS: 4 files, 0 findings |

The large per-case logs of the gates and the record are not committed. The first part's runs: `oracles-quick/`, `oracles-full/`.

## Findings

- **424, fixed.** Above.
- **426, open.** Above; proposed deviation C-216.
- **440, open, a wrong value that stays:** `struct B{T}; v::Union{Nothing,Fi{T}} end` with `Fi{T<:Q}`. `B{HT}` made before the membership has the field type `Union{}` for good, also after the membership: Julia computes a type's fields once and turns a failed bound into `Union{}`. Case `fieldbound`: every row says `Union{}`, and its "right" only means that old and new callers agree. Proposal: leave such fields uncomputed until the bound holds, or let the application raise. Proposed deviation C-217.
- **441, fixed:** `invoke` and composite assertions, above.
- **442, open:** a method that asks a membership only through its diagonal variable, `k(::Type{T}, x::T) where T` called with `Q`, still matches after the membership has ended; so does `convert(Q, x)`. Dispatch, not inference: a dynamic call has it too (E-793, `logs/diagonal-next.log`, the same on the fix). The likely place is the removal's walk in `src/gf.c` (read, not traced), which another stage changes. Proposed deviation C-218.
- **443, 468, 469, fixed:** the count, above.
- **465, 467, fixed:** the bits, above.
- **466, 470, 471:** the review's, recorded, not touched. The 3 wrong rows of its cases are 470.

## Rule choices (mine)

- **An application asks in its world, also where the type exists.** After a membership has ended, and in an older world, `Foo{HT}` raises. Values of the type made before stay.
- **A field's failed bound is no error of the application,** as in Julia. Its question gets no edge (440).
- **An answer that cannot be recorded is left to the run,** never folded.
- **A lower bound, or a bound that is another parameter, asks where an argument names a set.** With plain arguments neither does.
- **An evaluation at compile time that asked a membership is not used,** whatever it was given. The second run's count decides.
- **A type named in its own supertype asks until the supertype is known,** and keeps that where the declaration does not find it.

## What a short recheck should press on

- `evaluate_total`: that a second run which does not ask rests only on edges. The known exception is 470: a bound that is itself an application comes from the cache.
- `jl_add_super_bounds`: a type made during the supertype's evaluation and not named by it keeps both bits. While the found ones are settled, their bits are 0 for a moment; they name the type being declared, so no other thread can have them.
- `jl_membership_world` as the only place where `subtype.c` consults a membership (read: its 6 callers).
- `ask_open_bounds` now checks the bounds of every type with the bit, also where only a parameter asks.

## How to run

Each script takes a label, writes `logs/<name>-<label>.log`, and takes the tree in `JT`; run it through `tools-local/onnode.sh`. `run1.sh <label>` runs the tables, the images, the trimmed program, the diagonal case, the bits and two gates. One case: `table.sh <label> direct`, `pattern.sh <label> invoke`. Costs: `cost.sh 6`, `instr.sh`, `load.sh 3`.
