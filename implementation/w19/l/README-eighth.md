
# Eighth part: the series follows `next` 7fdfa7e0f8, every part built alone

The main session alone (2026-11-28; the user: "Continue with the work, one item at a time. Do not use any subagents
this round."). The seventh part's handover: rows 196 to 203 into the series; the parts not built alone, built; the
method-matching cost into the open issues; the inventory §5 and the plan. And what W-171's fourth part added on
`next` meanwhile: rows 204 to 208, and row 209 (below, §3).

## How to run (eighth part)

```
python3 l/amend-msgs.py                    # as a rebase's `exec` after each pick: the parts' messages for the rows
<tree>/julia l/run-tests.jl [file ...]     # the rows' testsets standalone (l/tests/, with subtype.jl's helpers)
TREE=<tree> bash l-queue.sh l-queue-<x>.txt  # a lane of parts built alone (l-parts.sh: build, Base's tests, gates)
python3 l/parts-table.py                   # the table of §4 from logs/l-part-*.log
bash k-run-head.sh <tag> [steps]           # the head's checks (as in the seventh part)
bash k-mbuilds.sh <tag>                    # the four trimmed programs on wt/w19-julia
```

## 1. The rows in the series

The seventh part's restack tool (`k/k-restack.py`) rebuilds the stack from `steps-v3.txt`; here the rows were carried
by history instead, in four steps in `wt/w19-patch`:

1. **The rows on the old head.** Each of `next`'s commits 20d5c1eaed to ba98f879c5 (rows 196 to 208) cherry-picked
   onto `w19-traits-v3-head` (branch `w19-v4-rows-raw`), the conflicts resolved by hand in the series' wording; then
   the comments scrubbed of the references' section numbers, each scrub folded into the row that wrote the line
   (by blame; branch `w19-v4-rows`, the target tree).
2. **Each row into its part** by a rebase with the rows as fixups (`git rebase -i` with a written todo): a row goes to
   the part that makes the functions it changes (by `git log -S`/`-G` over the series).
3. **What a row needs from a later part** was left out at its part's step and folded into that part in a second
   round: `may_intersect` at `Callable`'s argument test (row 200) into T12; row 197's drop at a member of a pattern
   bounded by a set, which reads row 195's `jl_chain_has_set_bounded_pattern`, into T14.
4. **The testsets** (§2) and the parts' messages (`l/amend-msgs.py`), each as fixups and a rebase.

The head's tree equals the target tree but for the place of `may_intersect`'s definition in `typeutils.jl` and the
wrapping of one comment.

| Row | `next` | Part | How |
|---|---|---|---|
| 196 (the walk replays the patterns bounded by a set) | 20d5c1eaed | T5 | `membership_bounded_patterns` beside the walk; `jl_membership_replay_sigs`, T9c's, follows in row 205 |
| 197 (a lookup at a set records its drops' absences) | 79e9f3321a | T7, its clause at a bounded pattern T14 | `ml_matches_dropped`, `drop_cells` need T7's absence signatures |
| 198 (a listed interference asked again in the query's world) | 9c12940b58 | T4 | where the interference clause for sets is made |
| 199 (past the walks' depth; a lower bound with parameters) | 268aef4b91 | T5 | `sig_places_past_depth`, `lower_bound_meets` placed before T5's `index_lower_bound_method` (the series has no per-function list) |
| 200 (a builtin's check is no proof about a set) | f708a0171a | T2d, its `Callable` site T12 | `may_intersect` beside T2d's `negative_fold_blocked` |
| 201 (a union's nesting is no depth) | e45b5b4198 | T5 | with row 199 |
| 202 (an unproved store test is not consistent) | 20730dea1c | T7 | with row 187 |
| 203 (a declaration's walk before the counter advances) | 0bbd759c13 | T5 | the counter's store moved after the walk in T5's and T6's forms |
| 204 (an image's activation walked before its world is published) | 196b8e344a | T8 | |
| 205 (the replays name the patterns bounded by the set) | 52a9913232 | T9c | |
| 206 (a lookup asks a lower bound's entries only of a marked method) | 545349d2e2 | T5 | the mark is a field of its own, `Method.sig_lower_bound`: `next` keeps it in `Method.declared_covers` bit 2, a field the series does not have (plan §5) |
| 207 (a listed interference between closed signatures read from the list) | 726ef30981 | T4 | with row 198 |
| 208 (an opaque closure's test about a set) | ba98f879c5 | T7 | needs `names_open_set` (T7) |
| 209 (the static check's three places) | 7fdfa7e0f8 | T5 (rows 196, 199), T7 (row 197) | §3 |

## 2. The rows' testsets

The gates of the rows as testsets in Julia's `test/subtype.jl`, in the plain style of the earlier rows (`@set`,
`member!`, `jl_delete_membership`), in the part that carries the fix (`l/tests/`). Each file passes on `next` and
fails on a build without the rows (`wt/w143-julia` d1e64d8b56; `l/run-tests.jl`):

| Part | Testset | Gate |
|---|---|---|
| T2d | "a builtin's check by an empty intersection about a set is no proof" | `n54` (its builtins) |
| T4 | "a listed interference is asked again in the query's world" | `n52` |
| T5 | "a membership's walk replays a pattern bounded by the set", "the walks reach past their depth and below a lower bound's top" | `n50` (at a pattern of the test's own: the kept forms come in T14), `n53` |
| T7 | "a lookup at a set records the pairs whose absence dropped a method", "a store's test about a set that inference did not prove is not consistent", "an opaque closure's call decides its test about a set only with a record" | `n51`, `n54` (its store), `n58` |
| T9c | "what a membership would replay names the patterns bounded by the set" | `n57` (at a pattern of the test's own) |

Not as testsets: `n55` and `n56` (races between threads, by their nature not a deterministic test) and `n49` (the
report's slice: a tool, not a case).

## 3. Julia's static check of the collectors' roots

On the head with rows 196 to 208 the check (`w163/sagc.sh`) finds **4 places in `gf.c`, all of the audit's rows**,
and `next` ba98f879c5 the same (`logs/l-sagc-head.log`): a union's component passed unrooted (`lower_bound_meets`,
row 199); the walk over the patterns bounded by a set re-reading the entries' table inside its loop, where the outer
loop could then read a table it did not test (row 196); a lookup's drops read where `cells_out` may be NULL (row 197,
twice; the drops are collected only where it is given). The audit's merges into `next` ran no static check. Fixed on
`next` (7fdfa7e0f8, row 209) and folded into T5 and T7; the check then finds 0 on `next` and on the head (15 files;
`logs/l-sagc-v5.log`, `../w171/logs/sagc-next-7fdfa7e0f8.log`). The playbook's list of checks says it for a merge.

**The C++ files** (`codegen.cpp` with `cgutils.cpp`, `engine.cpp`, `runtime_ccall.cpp`; `logs/l-sagc-cpp.log`):
`engine.cpp` and `runtime_ccall.cpp` 0. `codegen.cpp` 107 findings on `next` and 107 on vanilla with the same
analyzer, 104 equal by file, message and source line and the other 3 the same calls on lines the design rewrote.

## 4. The lookup past the counter in T5 (found by building T5 alone)

Built alone, T5 failed the ambiguity report's testset of T4: the report was silent. Row 203 runs the report at a
declaration in the entry's world before the counter advances, and T5's lookup (`ml_matches`, v1.13.2's) answers
nothing past the counter; the series gave the report a lookup past the counter only in T9c (`ml_matches_i`), and T8's
activation (row 204) would have been silent the same way. **The part that first asks past the counter carries the
lookup that can:** T5 splits `ml_matches` into the guarded entry and `ml_matches_i`, the lookup at any world, and the
report asks the second (`l/split-ml-matches.py`, applied to T5 to T9b: each of those commits is its earlier tree with
the split; from T9c on the trees are unchanged, T7 makes the split with its query world as before). T5 to T9b were
built again (`T5n` … `T9bn` below); T5's report testset passes.

## 5. Every part built alone

Each part from T2d on carries rows of this part, so each was built again; F4a, F4b, T2a, T2b and `up/27` had never
been built alone. Three lanes in `wt/w171-julia`, `wt/w19-check` and `wt/w19-julia`, `-j4` each (`l-queue.sh`,
`l-parts.sh`; logs `logs/l-part-<label>.log`, `logs/l-build<n>-<label>.tw-build.log`). A gate fails at a part that
lacks what it tests; the count grows with the parts. F4a and F4b ran `core worlds Compiler/inference` (the first run
named `facts`, a test file F9 makes: `logs/l-part-F4a.log`). The commits of T9c to T16b were built before §4's
rewrite: each tree is equal to the final commit's (T9c 469ff91bc7, T10 10e8e2cea8, T15 15ce8e66a7, T11 26cf195b50,
T12 e61769c172, T13 04b4adb7b7, T14 d84d7a1467, T17 c236f2fb7c, S3 86419d1582, T16a 03133014c0, T16b 8eb1dfd7c5;
the head ad99d1d2ae is 1be9309da2's tree).

| Part | Commit | Load at start | Wall | `sys.so` (bytes) | Base's tests | Gates (pass/all), stage gates | Library |
|---|---|---|---|---|---|---|---|
| F4a2 | 84fb1dfa1f | 6.15 | 768 s | 197,147,096 | `core worlds Compiler/inference`: 7,356,058 pass | 3/97, 0/9 | — |
| F4b2 | 5d857cb79a | 6.15 | 768 s | 196,817,464 | `core worlds Compiler/inference`: 7,356,058 pass | 3/97, 0/9 | — |
| T2a | 28697f3483 | 6.12 | 779 s | 197,862,768 | `subtype core`: 7,671,619 pass | 9/97, 1/9 | — |
| T2b | 8221ea5251 | 10.46 | 768 s | 197,958,528 | `subtype core`: 7,671,619 pass | 16/97, 1/9 | — |
| T2d | 79cb59c098 | 12.92 | 779 s | 198,362,040 | `subtype core worlds`: 7,671,856 pass | 24/97, 1/9 | — |
| T3 | 7b9c3bb3cf | 13.33 | 778 s | 198,361,208 | `subtype core`: 7,671,706 pass | 26/97, 1/9 | — |
| T4 | cefb93b6d1 | 5.75 | 778 s | 198,449,736 | `subtype core worlds`: 7,671,896 pass | 37/97, 1/9 | — |
| T5n | 0f7cc6d575 | 4.81 | 789 s | 198,359,024 | `subtype core worlds`: 7,671,939 pass | 55/97, 1/9 | — |
| T6n | aff10f4025 | 4.99 | 789 s | 198,587,560 | `subtype core worlds`: 7,671,977 pass | 57/97, 1/9 | — |
| T7n | d12fa2b00e | 6.32 | 779 s | 198,984,696 | `subtype core worlds`: 7,672,009 pass | 63/97, 1/9 | — |
| T8n | 879524f96b | 4.61 | 778 s | 199,073,576 | `subtype core worlds precompile`: 7,672,446 pass, FAILURE | 68/97, 1/9 | — |
| T9an | 783ab263ab | 5.79 | 789 s | 198,957,696 | `subtype core worlds`: 7,672,017 pass | 68/97, 1/9 | — |
| T9bn | 421278468a | 6.78 | 788 s | 198,792,096 | `subtype core worlds`: 7,672,021 pass | 69/97, 1/9 | — |
| T9c | 8f77e15f24 | 5.63 | 789 s | 198,666,704 | `subtype core worlds`: 7,672,026 pass | 72/97, 1/9 | — |
| T10 | 6158c4cd46 | 5.63 | 789 s | 199,178,232 | `subtype core Compiler/inference Compiler/effects`: 7,674,311 pass | 73/97, 1/9 | — |
| T15 | 1be62448fe | 5.63 | 789 s | 199,433,272 | `subtype core Compiler/inference Compiler/effects`: 7,674,316 pass | 73/97, 1/9 | — |
| T11 | 54ea35bbcb | 5.93 | 799 s | 199,938,064 | `subtype core`: 7,671,877 pass | 74/97, 1/9 | — |
| T12 | 5371806eb5 | 6.98 | 799 s | 200,099,352 | `subtype core`: 7,671,885 pass | 76/97, 1/9 | — |
| T13 | 8c7382fec8 | 6.98 | 799 s | 200,372,600 | `subtype core show`: 7,825,181 pass | 78/97, 1/9 | — |
| T14 | d500530dbb | 5.53 | 799 s | 200,640,200 | `subtype core show`: 7,825,195 pass | 82/97, 2/9 | — |
| T17 | 53dfb629c7 | 7.33 | 850 s | 209,777,248 | `subtype core Compiler/inference`: 7,673,761 pass | 82/97, 2/9 | exit 1 |
| S3 | 7775d4cb40 | 7.52 | 860 s | 209,722,680 | `subtype core`: 7,671,899 pass | 93/97, 9/9 | exit 1 |
| T16a | 6c1be1b453 | 6.72 | 860 s | 210,718,504 | `subtype core Compiler/inference Compiler/verifytrim`: 7,673,809 pass | 93/97, 9/9 | — |
| T16b | 8dc40fc4f1 | 5.91 | 861 s | 212,418,056 | `subtype core Compiler/inference Compiler/verifytrim`: 7,673,809 pass | 93/97, 9/9 | — |
| up27 | 05a669aa46 | 5.17 | 748 s | 194,272,424 | `core reflection`: 7,354,660 pass | 0/97, 0/9 | — |

- **T8's `precompile`:** in one call after `subtype`, `core` and `worlds` it raises at `UseBaz`
  (`!(haskey(Base.loaded_modules, Base.PkgId("Baz")))`); alone it passes, 469 of 469
  (`logs/l-T8n-precompile-alone.log`). Vanilla v1.13.2 raises the same way in the same call
  (`logs/l-vanilla-tests-together.log`): the test needs a process of its own, as the head's run gives it.
- **The library** loads from S3 on: at T17 it calls S3's `jl_get_module_trait_options`; at S3 its suite stops at
  `closed_check` (T16c), as in the seventh part. The suite passes at the head.
- **Every part compiles** (`make -C src`, 21 parts from T2d, no error or warning: `logs/l-compile-checks.log`), and
  every changed Julia file of every part parses.

## 6. The head

`w19-traits-v4-head` ad99d1d2ae (built as 1be9309da2, the same tree), 68 commits on v1.13.2.

- **The gates** (`logs/k-gates-v5.log`): 94 of 97 and the 9 stage gates. The three that fail (`n16`, `n18`, `n20`)
  call what the series does not make; their copies pass (`logs/l-gates-copies-v5.log`). Every gate of the audit,
  `n37` to `n58`, passes.
- **Base's tests** (`logs/k-tests-v5t.log`): `subtype`, `core`, `worlds`, `reflection`, `Compiler/inference`,
  `Compiler/invalidation`, `Compiler/effects`, `Compiler/verifytrim`, `facts`, `show`: 7,828,667 pass, 78 broken;
  `precompile` alone 469 pass.
- **The library's suite** 120 testsets; **the examples** 33, 129 and 10 checks (`logs/k-traitworld-v5f.log`,
  `logs/k-examples-v5f.log`).
- **The set-folds report** in its five modes finds nothing: the first 0 of 189,704 checks, the library's 0 of 185,352,
  images 0 of 1,409, a closed build 0 of 709 answers, threads 0 wrong in three runs; negative sites 53, 12 gated, 3
  open, as on `next` (`logs/k-folds-*-v5f.log`, `logs/l-folds-closed-threads-sites-v5.log`). The seventh part's head
  had 7,982 mismatches in the first mode: the audit's open shapes, now fixed in the series.
- **The four trimmed programs** (`logs/k-mbuilds-v5.log`): 0 errors each, each output equal to a session's, the PNGs
  equal.
- **The static check of the collectors' roots** (§3): 0 findings in 15 files.

**What plain code pays on the head (E-546;** no set declared, one thread, load 2.3–6.4):
- **Micro-timings** (`motiv/h-micro.jl`, minimum of 7 rounds, two rounds; `logs/k-micro-v6.log`,
  `logs/l-micro-three-v6.log`): `jl_subtype` 238.0–239.7 ns on vanilla, 263.3–266.4 on the head (+11 %),
  273.4–275.9 on `next` 7fdfa7e0f8; an intersection 278.2–279.9, 311.1–317.2 (+12 %), 324.6–326.2; the type cache
  77.9–78.1 and 77.9–79.9.
- **Method matching varies by build:** the head's first build 229.3–239.1 ns, two more builds of the same source
  197.6–198.6 and 207.6–208.3 (`logs/l-micro-rebuild-head.log`); `next` 200.5–217.3; vanilla 177.0–184.6. A
  bisection over the parts' builds put 196.6–207 ns at T8, T9a, T10, T12, T14, T17, S3 and T16b and the first head
  build's 235 ns at T16c, which changes only the compiler's Julia code (`logs/l-micro-bisect-*.log`,
  `logs/l-micro-parts-v6.log`). The profile of the lookup (`l/prof-matching.jl`, `logs/l-prof-matching-*.tsv`) put
  the first build's extra time in the method cache's hash probes (`jl_table_peek_bp`, a structural `jl_egal` per
  collision). A TypeName's hash mixes its module's build id, a time taken when the image is built: the tables' collisions
  differ from build to build. **Method matching costs plain code +10 to +18 % on the head, as on `next`;** a single
  build's timing is not a measurement of it. The seventh part's "+21 %" was one build.
- **The plain session** (`logs/k-plain-v6.log`, a warm-up and 3 runs interleaved): `using CSV, DataFrames` 666–737 ms
  against vanilla's 644–648 (one vanilla run 1,071 ms, the file system); the first work 4.48–4.50 s against
  4.43–4.44 s (+1 %); digests equal.
- **The nine loads** (`logs/k-loads-v6.log`, a warm-up and 2 runs): by facts 14 of 3,490 own image instances lost (G2
  2,799), plainly 426 of 4,694 (G2 2,673); the work after the loads 1.40–1.41 s by facts against 5.27–5.42 s; order B
  2.48 s against 6.27–6.29 s. As at the seventh part.

## 7. The standalone branches

`up/20` to `up/25` as single commits on v1.13.2 with the stack's messages: `up/20-noteq-once-v3` 645d97f620 (with
the test line that asks `which(!==, Tuple{Any, Any})`), `up/21-…-v3` 484de6cdd9 and `up/24-…-v3` 2007f51010 (the
stack's commits picked onto v1.13.2), `up/22-…-v3` 79074d7678, `up/23-…-v3` 11580f8ab3, `up/25-…-v3` d3b27afdea (the
old trees, whose stack commits need an earlier patch, with the stack's messages). `up/27` alone: built, `core` and
`reflection` pass (§5).

## 8. Where the plan was wrong or incomplete (eighth part)

- **Row 197 needs row 195**, a part later (T14): its drop at a member of a pattern bounded by a set reads
  `jl_chain_has_set_bounded_pattern`. The clause is T14's.
- **Row 200 reaches T12's code** (`Callable`'s argument test): its `may_intersect` there is T12's.
- **Row 203 needs a lookup past the counter at T5** (§4), which the series made only at T9c.
- **Row 206's mark has no field in the series**: `Method.sig_lower_bound`, a field of its own, where `next` uses a
  bit of `declared_covers` (which the plan removes as unread).
- **The audit's merges ran no static check of GC roots** (§3).

## 9. Not done, not verified (eighth part)

- **`test/trimming`** not run: its first step is `Pkg.instantiate()` with a registry, and the machine is offline.
- **The `.cpp` files' check** compared with vanilla by the same analyzer, not with Julia's CI's exceptions.
- **The thread races of rows 203 and 204** (`n55`, `n56`) are gates, not Julia testsets.
- **The remote branch `w19-traits-v2-cut`** (work-in-progress trees, commits without the co-author line) is kept:
  its deletion waits for the user's word.
