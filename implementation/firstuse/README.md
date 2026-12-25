# firstuse (E-995): the member check at first use turned off, as a test

**Question.** Can the check of a family's member at its first use go (proposal 2 of `writeup/reviews/2026-12-25-architecture.md`)? A wrong value or a crash without it refutes the proposal; a test that only misses the early error counts what a user would notice.

**Build.** julia c6ebde54d0, TraitWorld ee00780 (branch `firstuse`: unified 5df2936 with the check answered "nothing found"; not to be merged), experiments 24be3ece. Oracles: `../oracle-runs/firstuse/`, compared with `../oracle-runs/drops/`.

# Result

| Oracle | with the check | without it |
|---|---|---|
| corpus (engine off) | 366 of 484 | 366 of 484, the same rows |
| suites | known failures | the same |
| lib | 28 of 29 files | 23 of 29 |
| gates | 293 of 295 | 270 of 295 |

- No crash. No program with right members changes its answer.
- The 5 files and 23 gates more all test a wrong member (n72 counts records of the check). In 21 of the gates the early error is what is missed.
- **What the proposal rests on is not so.** It says an operation's result is asserted where it returns. It is asserted only where the compiler relied on the declaration: a value known by its trait alone. At a known type nothing is asserted (`direct.jl`), and the merged build has this too:

  | `gsz` declared `::Int`, the member's method returns `1.5` | with the check | without it |
  |---|---|---|
  | `gsz(FW(3))`, called directly | `1.5` | `1.5` |
  | through `via(x::Grow) = gsz(x)` | `ImplementError` | `1.5` |
  | from a `Vector{Grow}` | `TypeError` | `TypeError` |

  The value `1.5` is typed `Float64` throughout, so memory is safe. But a value outside the declared type goes on in silence, in a binary too (n123 prints `3.0`).
- **So the check cannot go as proposed.** It needs a replacement rule first: where trait-typed code calls an operation and inference finds a result outside the declared one, that call raises. Then the proposal's own sentence, "reported when the operation returns", is true. Whether a function of Julia's own (`length` of a wide range) falls under it is part of the question: called directly, it must keep Julia's meaning.

# Found on the way: a stale answer (finding 1009)

n304 kept an old answer after a more specific method. It has nothing to do with this test: `stale.jl` gives it with a right member on `next` and on the two builds before (12 of 30 rows, `logs/stale-*.txt`). Plain types are right on every build (`stale-plain.jl`).

    gsz(w::FX) = 1;  s(3); vec(3)      # vec: v = Vector{Grow}(undef, 1); v[1] = FX(n); gsz(v[1])
    gsz(w::FX{Int}) = 3;  vec(3)       # 1, not 3

- **Where** (`stale-where.jl`, `logs/stale-where.txt`): `vec`'s code tests for `FX{Int}` and has the old constant in its branch. Its edge for that branch is `Tuple{typeof(gsz), FX}` with the instance: an explicit `invoke` at the method's signature, which a more specific method does not end.
- **The rule at fault:** `split_case_edge!` (`Compiler/src/ssair/inlining.jl`) records a branch through `add_inlining_edge!`, which presumes that the call's dispatch has an edge of its own. A split at a set has none. The branch's edge has to be the dispatch at the branch's type.
- Repaired in stage `edge` (E-996).
