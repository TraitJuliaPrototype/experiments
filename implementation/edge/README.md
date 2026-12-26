# edge (E-996): code taken without a dispatch rests on the call it answers (finding 1009)

On `next` a correct program keeps an old answer after a more specific method is defined (`../firstuse/README.md`, "Found on the way").

**Builds.** Base ("`next`"): julia 569d9b62df (`wt/join-julia`, read only), TraitWorld 4e093c2, the ports as merged. Stage: the branch `edge` of julia (`wt/edge-julia`); the library and the ports are not changed.

# What decides, written before the first run on a changed build

*Nothing in this section is changed after the first run.*

The diagnosis to check: an operation's call at a set is split over the set's first members. A branch that is inlined or called directly records an `invoke` edge at the method's signature. The split itself records no edge, on purpose. So nothing says that the branch's *lookup* must still find this method.

The rule proposed: such a branch has the edges of an ordinary call at the branch's type. These are its lookup (the methods, and the memberships a dropped method lacks) and the code.

1. **The case.** `../firstuse/stale.jl`: 12 of 30 rows stale on `next`, 0 here. The same case across a package image: stale on `next`, right here.
2. **The random programs** (this directory, `gen.jl`): correct programs only, operations called at values known by their trait, then methods added, replaced and deleted, memberships declared and taken back, in a session and across images. Wanted: stale answers on `next`, none here, with the same seeds.
3. **The same pattern elsewhere:** every place of our changes that uses code without a dispatch has a verdict, and a test where one is possible.
4. **The cost,** against `next` by turns, within 2 %: the codes that end when the ports load; what ends in `drops`' random test; ODECore's first solve; the target session without its builds; the first check of a new session. Where it is more, a profile says why.
5. **The gates** n322 on fail on `next` and pass here. The oracles fail only where `tools/oracles/known.txt` says so; `comp` gives the verdicts of `../join/logs/comp`.

What would show the rule wrong:
- a stale answer that is left, in a program whose answers all come through a split;
- code that ends at a load though no lookup of its branches changed (then the edge is wider than the branch);
- a caller that ends because code *below* a branch called through a pointer ended (open issue 167: such an invalidation stops at the branch).

# What holds

Builds: `next` is julia 569d9b62df, or 0b4faef7e2 where the log's first line says so (`next` moved on by stage `price`, which is merged into the branch). The stage is julia **89c4464655**, TraitWorld 4e093c2. A log's first line names its build. By turns: the two arms in alternation, medians.

| What | Wanted | `next` | Here | Log |
|---|---|---|---|---|
| 1. The case of 1009, 30 rows | 0 stale | 12 stale | **0** | `logs/case-*.log` |
| 1. Across images (n323, 42 rows) | 0 wrong | 25 wrong | **0** | the same |
| 2. Random programs in a session, 200 seeds, 22,000 answers | none stale | 24 seeds, 27 answers | **0** | `logs/rand-*.log` |
| 2. Random programs across images, 240 runs, 48,000 answers | none stale | 63 of 238 runs, 92 answers | **0** | `logs/randimg-*.log` |
| 2. The same fault as a crash | no crash | "Unreachable reached" | `MethodError` | `logs/crash-*.log` |
| 3. A program's kept check after an edit: n324, 16 rows; n325, 12 rows | equal to a new check | 2 and 7 wrong | **0** | `logs/checks-*.log`, `logs/probes/n325-*.log` |
| 4. Code of images that ends when packages and ports load | the same | 3,956 pieces | 3,956, the same ones | `logs/lost-*.log` (57b50450b8) |
| 4. `drops`' random test: ended though it need not | the same | 7,543 of 12,000 | 7,543 | `logs/older/rand-*.log` |
| 4. The same across images | the same | 3,304 of 43,200 | 3,304 | `logs/older/randimg-*.log` |
| 4. ODECore's first solve, 11 by turns | within 2 % | 21.9 ms | 21.8 ms | `logs/solve.log` (57b50450b8) |
| 4. The target session without its builds and without the start of the process, 7 by turns | within 2 % | 4,763 ms | 4,687 ms, −1.6 % | `logs/times-prompt.txt` (57fa4a5fbe) |
| 4. The first check of a new session, 5 by turns | within 2 % | 2,170 ms | 2,141 ms, −1.3 % | `logs/first-off.log` (846cabf6b4) |
| 4. Instructions: loads, inference of Base's functions, 300 callers of a split; sizes of six images | within 2 % | | −0.63 % to 0.00 % | `logs/cost.log` (846cabf6b4) |
| 5. n322, n323, n324, n325 | fail, pass | 24, 25, 2, 7 rows fail | pass | above |
| 5. The oracles | only what is known | | base 2, corpus 118 (366 of 484 pass), gates n75 and n130 (307 of 309 pass), lib 1 of 29, suites 2, scan 2, record 694 lines: all known; mbuilds 4 programs, 0 errors. `.fails` of all but `record` identical to `join`'s and `price`'s | `../oracle-runs/edge/` |
| 5. `comp`, engine on | `join`'s verdicts | | equal: Uncertain 81/81, RingBuffers 23/23, SortedMaps 31/33, Numerics 61/61, TextTables 47/49, Lab 35/36; tests, pairs, outputs, trimmed builds, what builds ahead (counts) equal | `logs/comp/` |
| The random tests of `drops`, `ends`, `m510` and its review | as `next` | | the same line for line | `logs/older/` (846cabf6b4) |

- **The numbers of 57b50450b8 and 57fa4a5fbe stand for the final build.** The commits after them change only code that runs in a closed check or a closed build, and `price`'s merge, which has its own measurements.
- **−10.6 % of the target session is no gain and must not be quoted.** `logs/times-prompt.txt` says 6,052 → 5,413 ms "without its builds". The difference is the line `start`, the start of the process: 1,224 → 656 ms. On `next` single starts took 0.67 to 1.66 s, here 0.64 to 0.78 s. In `join`'s own runs the start takes 609 and 607 ms. The instructions of a load are the same (`logs/cost.log`). Most likely `next`'s files were not in the file cache; that is not proven.
- **The six wrong seeds of `m510-review`'s test** are finding 934's, the same six as on `next` and in stage `ends`.

- **`comp`, later packages: one number differs, and it is not this stage's.** The load of FillArrays ends 612 pieces of Julia's own code in the plain arm, 124 in `join`; 178 for 176 in the typed arm. `price`'s build alone gives the same 612 and 178 (`logs/late-price.log`), 57fa4a5fbe gave 124 and 176. 516 of the 612 are the compiler's code. Finding 1015.
- **The sizes of `comp`'s trimmed binaries** differ by −0.22 % to +0.02 %, their outputs are equal.
- In `comp`'s list of what builds ahead, some entries show another of their reasons first. The counts are equal.

# The rule, and what each commit is for

1. **57b50450b8, a branch of a session's split.** A branch that is inlined or called directly now has the edges of an ordinary call at the branch's type: its lookup, with the memberships a dropped method lacks, and its code. A branch called through a pointer keeps none (open issue 167).
2. **57fa4a5fbe, an inference with constants names no code that read more of the program** (`closed_reads_less`, `codeinst_as_edge`). It is needed.
   - A frame inferred with constants names its instance's cached code as its edge, where that code's edges cover its own.
   - The first commit makes the two sets of edges equal more often. But the cached code may have read a set's members while the frame did not, and no edge says so. The caller then took the notes of the code.
   - Without the condition a correct program of gate n263 is refused: "unbacked: it splits over the members of `Callable{…}`". With it the program builds (`probes/reads_less.sh`, `logs/probes/reads_less.log`).
3. **846cabf6b4, a closed split records its lookups.** A program's check and a trimmed build split over every member and leave nothing to dispatch. So the split rests on all of its lookup, also on "no method takes this member", as an ordinary call does. Before, 7 of n325's 12 rows were stale.
4. **89c4464655 takes one part of 846cabf6b4 back:** the edges of a package's check at a function barrier (1013, below).

Four files of the compiler, +55 −17.

# Every other place that takes an answer or code without a dispatch

| Place | Its edges | Verdict |
|---|---|---|
| `split_case_edges!` (inlining.jl), a session's split | the branch's lookup and code | repaired (commit 1) |
| `SplitCallInfo` with `closed` | its whole lookup | repaired (commit 3) |
| A package's check at a function barrier (`abstract_call_gf_by_type`, `DeclaredResultInfo` with an inferred result) | none | **stale, on `next` too: 1013.** `probes/package.jl`: 3 of 5 rows |
| `closed_modular_result`: a package's check that stops at a declaration and narrows the result by Julia's cached code | none | **stale, on `next` too: 1013.** `probes/settled.jl`: 2 of 2 |
| The library's bounds check, its kept lookups (`validity`, `lookup` in `bounds.jl`) | made by hand; none for a method the lookup dropped | **stale, on `next` too: 1012.** `probes/bounds.jl`: 1 of 6 |
| `DeclaredResultInfo`, `CallableCallInfo` at a declaration | none | right: the result is the declaration's (`probes/declared.jl`, 4 of 4) |
| A branch through a `:caller_world` pointer; the split's table | none | right by design: it dispatches in the caller's world (issue 167) |
| `MemberLeftInfo` | passes on those of its call | right |
| `closed_forwarder_call`, a hand-made `MethodMatchInfo` | not covering, so a missing-method edge too | right (n325, "the forwarder's wrapper") |
| `add_absence_edge!`, `record_memberships!`, `_hasmethod_tfunc`, `applicable` | the lookup's cells | right, by reading |
| `facts_return_type` (stage `price`) | the lookup's, for each match | right, by reading |
| `_add_edges_impl` at a union split, `add_missing_edge!` | they are the ordinary way | right |
| `rtsite_target`, `compileable_specialization_for_call` | none | right: they choose what to compile, not an answer |
| `carries_module_code`, `binds_kept_same_type` | none | not probed. They run in closed checks only and decide whether a declaration is taken |
| The inliner's `_findsup` for Core's functions | none | right: their methods are fixed |

# What went wrong on the way

- **A gate caught my own change.** 846cabf6b4 also gave the function barrier the edges of the call it infers. The library reads a frame's edges as "the code this entry reaches" (`_check_reach`, `package.jl`). But the callee behind a barrier is checked at its own signature. So a fault at the callee's box became the caller's, and gate n82 refused a correct method (`dup3!`). It is taken back.
- **The pattern:** the edges serve two readers. Julia asks them "what ends this code", the library "what does this code reach". A stale answer at a barrier can be repaired only when the two are told apart.

# The oracle `record`

- **The 13 lines that differed from `join`'s in the first run were lines that vanished,** at one site of ODECore (`getproperty(::Dynamic{…})`, 16 lines in `join` and `price`, 3 in that run). "app-ode … 3 in I1" is a known row, the same in `join`, `price` and here.
- **The cause is the run, not the build.** It shared a depot with the oracle `scan`, whose images were made without the recording. So its session made and read less code: 110,788 invokes read against 293,881 (`logs/first-build/record.counts`).
- **In a depot of its own** it reads 294,202 and the 16 lines are back (`../oracle-runs/edge/record.*`). Against `join`'s run three lines are new, all known kinds. Two are at `Compiler.return_type_tfunc` and came with `price`, whose own run has them. One is at `Base.with_output_color`, which comes and goes between runs (174 or 175 lines there in the runs of earlier stages).
- `sagc` was run on 57fa4a5fbe only: 0 findings. No C source has changed since.

# Findings

- **1009** Repaired.
- **1011** A method deleted by code that runs in an older world leaves callers in the new world with the old answer, where two methods tie by memberships. `next` has it too, no split is involved, so it is not this rule (`probes/tie_deleted.jl`: 4 rows here and on `next`). Plain v1.13.2 gives the right answer to a plain equivalent, and so do both our builds (`probes/tie_plain.jl`, `logs/tieplain-*.log`).
- **1012** The library's bounds check keeps a verdict after `@implement` brings back a method its lookup had dropped: "fully typed" stays, a new check says no (1 of 6 rows of the probe). `next` too; the engine is on. Proposal: the lookup's cells as edges (`jl_matching_methods_cells`), as the compiler's own lookups have them.
- **1013** A package's check of one function (`fully_typed(f, types; package = true)`) keeps its verdict after the callee changed, at a function barrier and where it stops at a declaration. `next` too. Plain Julia has no such check. The simple repair, the callee's code among the edges, breaks gate n82. Proposal: the library's reach is recorded apart from the edges; then both places name their lookup and its code.
- **1014** The oracle `record` reads 2.6 times less when it shares a depot with `scan`. It needs a depot of its own.
- **1015** Since stage `price` (julia 0b4faef7e2) a package that adds `Array{T,N}(::ItsType)` ends 516 pieces of the compiler's code instead of 28 (FillArrays, plain packages). Seen on `price` alone. Likely, not checked: `facts_return_type` calls inference from inside a type function, so the compiler's functions are one larger cycle, and one weak call in it reaches them all. The compiler runs in a world of its own, so a session's inference should not be slower; not measured.

# What I chose

1. A closed split records its whole lookup, not that of each branch. A member that no method takes is part of its answer.
2. 1013 is not repaired here: it is older, it is no split, and the repair needs a change to what the library reads.
3. n325 holds the rows of a program's check only. The rows of 1013 are in `probes/package.jl`.
4. `NEXTJT` in `common.sh`: the merged build is measured against `price`'s tree, the `next` of today.

# How to run

Each script's first lines say what it does and give its command. `random.sh`, `case.sh`, `checks.sh`, `cost.sh`, `solve.sh`, `first.sh`, `lost.sh`, `older.sh`, `sessions.sh`; the probes: `A=edge|next`, `common.sh`, then `$J --project=$LIB probes/<name>.jl` (`bounds.jl` with `ENGINE=on`).
