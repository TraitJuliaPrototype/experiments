# m424: an answer about an open set that inference folds is kept with an edge to what can change it (findings 424, 426)

- **Build:** julia `m424` 751b8964a9, off `next` 91711cfeda; TraitWorld fcf25c3. Baseline: `next` 91711cfeda (`wt/m384-julia`). `src/gf.c` and `src/toplevel.c` are not touched.
- **State:** all planned work built except 426; gates n180 and n181, the full matrix on the final commit (below), not reviewed, not merged.
- **Which build a log is of:** its first line. All logs on the fix are of 751b8964a9.

## The defect

`struct Foo{T<:Q} end; make(x::HT) = Foo{HT}`, compiled while `HT` is no member of the trait `Q`. Inference evaluated the application, saw it throw and folded it to a raise, with no record that the answer rests on a membership. The membership is then added:
- the caller is not compiled again, and runs into the place after a call "that never returns": "Unreachable reached", signal 4;
- the runtime has a defect of its own: the type cache holds `Foo{HT}` from the first application on, so after the membership has ended the application still succeeds.

## The rule and the fix

**Each application asks its bounds at open sets, in its world; what inference folds from the answers has their edges.**

1. **The runtime notes the questions** (`src/jltypes.c`). `jl_apply_type_noted` applies the type for inference and returns, beside the answer, each question about a set that a bound asked: `a`, `b`, whether `a <: b`. The check of the bounds is the runtime's own, so nested, lower, dependent and several bounds, aliases and partial applications need no code of their own.
2. **Inference keeps the edges** (`tfuncs.jl`, `noted_apply_type`). A raise is folded with the failed bound's absence, a type with the memberships of the met bounds: the same two functions as `isa`. An answer whose edge cannot be recorded is left to the run. In a semi-concrete evaluation the edge goes to the frame that asked.
3. **Effects** (`apply_type_nothrow`, `builtin_effects`). An application that can ask a set is not proved without its edge, and is not consistent where it may throw.
4. **At run time a type in the cache is asked again** (`jl_apply_type_asking`), if one of its bounds, or one of its supertype's, names a set. One bit of the type's name says so, computed at its declaration.
5. **A closed build folds every answer:** its memberships are final.

281 lines added in 8 files, with comments, of which 173 C.

## Before and after

Each condition is a process of its own. The caller is compiled with no membership, and asked again after: the membership; in the old world; the membership ended; a new caller compiled then; the membership again. `plain` is the call, `try` the call inside a `try`.

| probe | `next` | the fix |
|---|---|---|
| E-790, `table.sh`: 29 conditions × 2 (`logs/table-*.log`) | 0 of 58 right; all but `dynamic` crash | 58 of 58 right |
| E-791, `pattern.sh`: 44 other places (`logs/pattern-*.log`) | 30 right, 14 wrong (4 crashes, 10 wrong values) | 39 right, 5 wrong: the generators (426) |
| E-792, `images.sh`: the caller in a package's image; the membership in the session, in an image before it, after it, ended (`logs/images-*.log`) | 3 of 5 crash, `ended` wrong | 5 of 5 right |
| E-792, `trimmed.sh`: the program trimmed (`logs/trimmed-*.log`) | as the session; 0 errors, 2 warnings | the same |
| gate n180, the crash and the wrong value inside `try` | fails, signal 4 | passes |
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
| `typeintersect`, `typejoin`, `<:` on types inside a constant tuple or `NamedTuple` (443) | wrong value: evaluated while compiling | not evaluated with a constant that holds a set |
| a generator: 5 cases (426) | wrong value | **not fixed**, below |

A row is right where the old caller answers as one compiled afresh. Right on `next` and on the fix: `isa`, `typeassert`, return type, field, global, `Vector` and `Memory` stores, `new`, `applicable`, `hasmethod`, `which`, varargs, opaque closures, `typejoin`, `promote_typejoin`, `convert` (but see 442).

Read, not probed: the optimizer's own `⊑` queries that keep no record (deviation C-51, open).

## 426: a generator asks a membership

`@generated h(x) = x <: Q` keeps its first answer. The means do not carry it with little code. It would take:
- a recorder in `subtype.c`, where a membership is consulted, for as long as the generator runs, per task (a generator can yield);
- the noted pairs as edges of the generated code. The place exists: a generator may return a `CodeInfo` with edges;
- the edges of the generator's **own** code. In `genspecialized` the question is folded in a callee, `k(::Type{T}) where T = T <: Q`, so nothing is asked when the generator runs. These have to be collected through its call graph.

The alternative rule: **a generator must not ask a membership**. It is refused where it does, as a generator that calls `eval` is, and the question goes into the generated code, which has the edge (condition `generatedcode`). My proposal is the rule: it is sound, and Julia already says that a generator may only see methods defined before it. It has the same limit at a folded callee, so a refusal needs the callee's edges looked at once, when the generator is compiled.

## Costs (E-794)

`logs/cost.log`, 6 alternating rounds in one job, one node:
- **Inference** of 20 plain functions full of applications: minimum 22.87 to 23.2 ms, against 22.9 to 23.36 ms on `next`; 14.0 MB in both. No difference.
- **Code whose types are known** pays nothing: the application is a constant.
- **A plain application made at run time pays 3 to 15 ns**, so the brief's "plain code pays nothing" does not hold there: `Vector{T}` 72 to 87 ns, `Pl{T<:Real}` 67 to 78, `Dict` 38 to 48, a two-parameter type 34 to 37. In instructions (`logs/instr.log`): 1201 to 1407, 1132 to 1245, 753 to 806. An alias (`Vector`) pays most, as its result is walked. A bit on each type instead of on its name would remove the walk; not built.
- **At a bound that names a set:** 112 to 227 ns. This is the bound asked again.

## The oracles

The full matrix on the final commit, with 2 gates of this stage's among them (`oracles-full/summary.md`): **no FAIL**; every verdict is PASS or known.

| oracle | verdict |
|---|---|
| corpus | known: 189 of 206 pass, 17 expected failures of deviation rows |
| gates | known: 183 passed, 1 failed (issue 289) |
| lib, suites | known (309, E-373): 25 of 26 files; the TDE suite passes |
| mbuilds | PASS: 0 errors, output equal in every program |
| base | known (304): `Compiler/inference` 1846, 10, 1856 and `Compiler/inline` 358, 4, 362, the counts of `next` (`../oracle-runs/merge-m384-m1/verdicts.txt`) |
| scan | known (301, E-615) |
| record | known (299, 308, T-207, T-208) |
| sagc | PASS: 4 files, 0 findings |

The large per-case logs of the gates and the record are not committed. An earlier commit passed `--quick` (`oracles-quick/summary.md`).

## Findings

- **424, fixed.** Above.
- **426, open.** Above; proposed deviation C-216.
- **440, open, a wrong value that stays:** `struct B{T}; v::Union{Nothing,Fi{T}} end` with `Fi{T<:Q}`. `B{HT}` made before the membership has the field type `Union{}` for good, also after the membership: Julia computes a type's fields once and turns a failed bound into `Union{}`. Case `fieldbound`: every row says `Union{}`, and its "right" only means that old and new callers agree. Proposal: leave such fields uncomputed until the bound holds, or let the application raise. Proposed deviation C-217.
- **441, fixed:** `invoke` and composite assertions, above.
- **442, open:** a method that asks a membership only through its diagonal variable, `k(::Type{T}, x::T) where T` called with `Q`, still matches after the membership has ended; so does `convert(Q, x)`. Dispatch, not inference: a dynamic call has it too (E-793, `logs/diagonal-next.log`, the same on the fix). The likely place is the removal's walk in `src/gf.c` (read, not traced), which another stage changes. Proposed deviation C-218.
- **443, fixed:** constants that hold a set, above.

## Rule choices (mine)

- **An application asks in its world, also where the type exists.** After a membership has ended, and in an older world, `Foo{HT}` raises. Values of the type made before stay.
- **A field's failed bound is no error of the application,** as in Julia. Its question gets no edge (440).
- **An answer that cannot be recorded is left to the run,** never folded.
- **A lower bound counts as asking a set** (`T>:S`), as the parameter may be one.
- **A constant that holds a set is not evaluated with while compiling.** It is looked for in immutable fields, to a depth of 4; below that, and in mutable containers, it is not seen.

## What a reviewer should press on

- `ask_open_bounds`: whether it raises exactly where a first application does. The parameters passed are not asked again.
- The limits of 443: depth 4, mutable containers.
- `invoke_disjoint`: the raise rests on one argument's final absence.
- `noted_bounds` is the thread's variable: an application must not yield, nor call inference.
- The image's and the trimmed build's rows of n181 and `trimmed.sh`.

## How to run

Each script takes a label, writes `logs/<name>-<label>.log`, and takes the tree in `JT`; run it through `tools-local/onnode.sh`. `run1.sh <label>` runs the tables, the images, the trimmed program, the diagonal case and the two gates. One case: `table.sh <label> direct`, `pattern.sh <label> invoke`. Costs: `cost.sh 6`, `instr.sh`.
