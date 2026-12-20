# ne5-review: the review of move 2's fifth stage (E-683 to E-686)

The review of stage ne5 ([the review](../../../writeup/reviews/2026-12-20-ne5.md), design branch `ne5-review`): probes
that try to make the bounds engine accept what must be refused, the tripwire's controls, the merge candidate with
stage w316 (question 5), and the stage's counts read again from their logs.

- **julia** `ne3` f5889f50ce (`wt/ne3-julia`, read only), the stage's; for question 5 `wt/ne5r-julia`, branch
  `ne5-review` d6bdd51ceb: `next` 0d77133d45 merged with `ne4-review` 20b48b0ba0 (no conflict), seeded from
  `julia-next`'s built tree (`wt/ne5r-seed.sh`, `seedcheck.sh --fix`: 17 manifests rewritten), built on a node
  (`BUILD EXIT 0`, 910 s).
- **TraitWorld** `ne5` 333f358 (`wt/ne5r-tw`, read only); branch `ne5-merge` is `ne5` merged with `unified` 47e4f2b,
  which is an ancestor of `ne5` ("Already up to date"): the same tree.
- **The setting:** `common.sh` (as `../ne5/common.sh`; `JT` chooses the julia tree, `DEPOT` the depot). `SETTING=on`
  (the default) stacks `../ne5/prefs-on/`: the engine compiled in, the engine of every module's end.

## How to run

```
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne5r-exp/implementation/ne5-review/rows.sh <label> [row prefixes…]
  ROWS=<dir>          another directory of rows (../must-refuse/rows: the corpus)
  RUNNER=ctl_holds.jl the predicate's control (F1): `holds` denies at its limits and reads a constant's fields
  RUNNER=ctl_table.jl the tripwire's control: the table of builtins removed
  FTA2_CONTROL=entry  the stage's control: the entry routes no call to the engine's rules
  SETTING=off         the present check
  JT=wt/ne5r-julia DEPOT=wt/ne5r-depot-next …   question 5's julia
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne5r-exp/implementation/ne5-review/cores.sh <label>   # ../ne5/cores.jl
tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne5r-exp/implementation/ne5-review/notyet.sh <label>  # question 6
batch1.sh … batch4.sh: the runs of this review, in order (batch2.sh: question 5)
```

- `rows/`: the review's rows in the corpus's format (`r*.jl`), each run in a process of its own by `../ne5/corpus.jl`.
  A must-refuse row's `:holds` check runs the entry at `Int` (or `D13{Int}`): `false` where it raises at run time.
- `ctl_holds.jl`, `ctl_table.jl`: a control redefines one function of the engine in its own process, then runs
  `../ne5/corpus.jl`. Neither changes the engine's source.
- `pkgs/R5NYPkg`, `env-ny/`: row Q7 as a package of its own (question 6). `env/`: the cores' environment on `wt/ne5r-tw`.
- `diag_r7b.jl`: R7B's verdict read directly.

## Results, 2026-12-20

One compute node (csp14c01), QoS standby, 4 cores a job, the node's load 11 to 28 of 128 (each log's header).

### E-683: the review's rows (question 1)

`logs/rows-r1.log` to `rows-r5.log` (julia ne3 f5889f50ce, TraitWorld 333f358, the
bounds engine); `logs/rows-present-r1.log` to `rows-present-r3.log` (the present check, `SETTING=off`).

| row | what | bounds engine | present check |
|---|---|---|---|
| R1 | a constant of the module's struct holding `T`, `=== Tag1(Int, 1)` | **accepted; `r1(1)` raises** | refused |
| R1B | R1, the struct made by `new` in the method | **accepted; raises** | refused |
| R1C | R1's constant given to `string` | refused (the declared result's `convert(Int64, String)`) | refused |
| R1D | R1's constant given to `isequal` | refused (the same) | – |
| R2 | `typeof(x) === D13{Int}`, `x::D13{T}` (`T` at depth 13) | **accepted; raises** | **accepted** |
| R2B | `x isa D13{Int}` | **accepted; raises** | **accepted** |
| R3 | `(T, 1, …, 32) === (Int, 1, …, 32)` (33 elements) | **accepted; raises** | refused |
| R4 | the stand-in thrown, `e isa Int` in the `catch` | refused | refused |
| R5 | an own keyword callee with `@nospecialize` | refused | refused |
| R6 | a splat of `(T, x)` into an own callee testing `a === Int` | refused | **accepted** |
| R7 | an own function given to `finalizer` | refused, not yet only (`Base.finalizer` given the module's code) | refused |
| R7B | `c.n = "unset"` at a field `n::Int`, concrete types | **accepted; raises** (`logs/diag-r7b.log`: result `Union{}`, 0 faults, the obligation `setproperty!(Cell7B, Symbol, String)`) | refused |
| R7C | `x > 0 && push!(v::Vector{Int}, "one")`, concrete types | **accepted; `r7c(1)` raises** | refused |
| R7D | an own function given to `Core.finalizer`, its body a call no method takes (`+(::Int, ::String)`) | **accepted** (`logs/rows-r5.log`): no edge from `FinalizerInfo`, the frame's fault not read | refused (`rows-present-r3.log`) |
| R7E | R7D's function called directly | refused, `nomethod` | refused |

- `grep '^  tripwire: ' logs/rows-r1.log`: 0 hits in every row, R1 to R3 included.
- R1 to R3 (F1): `holds`, the entry's predicate, reads no field of a constant (R1, R1B), stops at depth 12 of a type
  with "no stand-in" (`holds_standin`, R2, R2B), and reads no tuple longer than 32 (`holds_val`, R3). Julia's own
  `===`, `isa` and `typeof` then answer at the stand-in.
- R7D (F3): the verdict reads a frame's notes only through Julia's edges (`reach_notes`).
- R7B, R7C (F2): an obligation on Julia's code at concrete types whose Julia result is `Union{}` (the callee raises
  there: `convert(Int, ::String)` inside `setproperty!`, `push!`) types its branch as dead; an entry whose result is
  `Union{}` is exempt from rule 10.

### E-684: the controls (questions 1 and 2)

| control | rows | result | log |
|---|---|---|---|
| `ctl_holds.jl` (the predicate denies at its limits, reads a constant's fields) | R1, R1B, R1C, R2, R2B, R3; R1D, R7C | **R1 to R3 refused for their own reason** (`nomethod: convert(Int, String)`); R7C still accepted | `rows-ctlholds-r1.log`, `rows-ctlholds-r2.log` |
| `ctl_table.jl` (the table of builtins removed) | corpus A3, E, E5E1, Q10, Q18, Q19, Q27, R1 | 9 hits in 7 rows; each row refused (6 only as not yet) | `rows-ctltable-r1.log` |
| `FTA2_CONTROL=entry` | the same 8 | 14 hits in 8 rows; each refused | `rows-ctlentry-r1.log` |
| `FTA2_CONTROL=return_type,library` (the stage's control, again on 333f358) | corpus E5A4, E5C1, E5C2, Q22, Q23, Q24 | 3 hits (E5C2, Q22, Q23), as `../ne5/logs/corpus-bounds-ctl4.log` on `ba622b5+dirty` | `rows-ctlstage-r1.log` |

### E-685: the merge candidate (question 5)

julia `wt/ne5r-julia` d6bdd51ceb, TraitWorld 333f358, a depot of its own (`wt/ne5r-depot-next`); `batch2.sh`.

| check | julia ne3 (the stage's) | the merge candidate | log |
|---|---|---|---|
| the corpus, 163 rows | 155 pass, 3 expected; 95 / 12 / 4; 0 hits | the same, row by row (`diff cls-ne3.txt cls-next.txt`: none) | `rows-corpus-next.log` |
| the review's rows | R1, R1B, R2, R2B, R3, R7B, R7C accepted | the same | `rows-next-r1.log` |
| `TableCore`, `ODECore` | 10/4/7, 66/2/60; 0 hits over 102 and 10,752 statements | the same, entry by entry (`diff vcores-ne3.txt vcores-next.txt`: none) | `cores-next-r1.log` |
| `ODECore` warm per entry | 9.55 ms, 100.9 times plain inference | 9.45 ms, 100.0 times | `cores-next-r1.log` |
| gates n130 to n132 (experiments main ceeb461a), the setting off | – | 3 of 3 pass | `gates-next-off.log` |
| the same, the setting on (the engine compiled in) | – | 3 of 3 pass (the library's image in that depot 22.6 MB, the engine's; off 10.1 MB) | `gates-next-on.log` |

- `cls-*.txt`: each row's id, expectation, verdict and class, from the two corpus logs (159 of 163 lines parse; the
  summaries agree: 155 of 163, 95 / 12 / 4). `vcores-*.txt`: each entry's verdict line, stand-in numbers masked.
- `TableCore`'s ratio against plain inference is not stable: its plain baseline took 3.3 ms in the stage's run and
  12.4 ms here for the same 21 entries (ratio 12.9, then 3.1).

### E-686: "not yet" in an image's path (question 6)

`logs/notyet-r1.log`: row Q7's package precompiled in a fresh depot with the engine compiled in: `BoundsCheckError …
q7p: notyet: not yet: another owner's undeclared function given the module's code`, "failed to precompile", 0 images;
a second process the same (nothing served).

## What is left

The fixes the review names (its "What blocks the merge"); the review's rows join `../must-refuse/rows/` with them. Open
issues 339 (F1), 340 (F2, F5), 341 (F3, F4); traits T-205 and T-206 (the present check's misses).
