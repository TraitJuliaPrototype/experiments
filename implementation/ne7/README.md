# ne7: the raise rule at each split of a call (finding 349), and finding 345 located (E-701 to E-703)

Move 2's seventh stage ([the engine's design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md) §2, §3, §5): the
one wrong acceptance [the review of ne6](../../../writeup/reviews/2026-12-20-ne6.md) left (finding 349, which blocks
switching the engine on) fixed at its rule, and the frames no edge reaches (finding 345) located.

- **julia** `ne5-review` d6bdd51ceb (`wt/ne5r-julia`, read only), the same commit as `next`. No change.
- **TraitWorld** `ne7` (`wt/ne7-tw`, off `unified` 6243555): `src/bounds.jl`, commits 09d616d (the rule per split) and
  fcf25c3 (the owner and the notes per package checked). Measured head: named in each log's header.
- **experiments** `ne7` (`wt/ne7-exp`, off `main`): this directory, the corpus's new rows, `../../tools/oracles/known.txt`.
- **The setting:** `common.sh` (as `../ne6/common.sh`, with this stage's `LIB` and `DEPOT`, `wt/ne7-depot`).
  `SETTING=on` (the default) stacks `prefs-on/`: the engine compiled in, the engine of every module's end.

## How to run

```
tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/final.sh <label>   # rows.sh, then cores.sh
tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/rows.sh <label> [row prefixes…]
  ROWS=<dir>     the rows (default ../must-refuse/rows: the corpus)
  SETTING=off    the present check (the library as users get it)
  LIB=wt/ne6-tw DEPOT=wt/ne6-depot   the engine before this stage (6243555)
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/cores.sh <label>   # cores.jl
tools-local/onnode.sh -c 4 -t 1:55:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/gt39.sh <label>    # ../fts3/gt39.jl
tools-local/onnode.sh -c 4 -t 1:30:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/batch2.sh <label>  # E-701's three arms on the new rows, E-703's probe
tools-local/onnode.sh -c 4 -t 0:30:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/dbgrows.sh <label> # rows-dbg/, both engines
CORES=8 MEM=64G LIB=wt/ne7-tw DEPOT=wt/ne7-depot-oracles wt/ne7-exp/tools/oracles/oracles.sh wt/ne5r-julia ne7-quick --quick
```

- `rows.sh`, `gt39.sh`: as `../ne6/`; the runner is `../ne6/corpus.jl` (after each row: the tripwire, the frames read past
  both walks, the predicate's undecided answers).
- `cores.jl`: `../ne6/cores.jl`, then the calls the raise rule read at their splits and the splits read (both cores, four
  checks each).
- `dbg/probe_splits.jl`, `dbg/probe_splits2.jl`: plain Julia's result and exception type at each split of the new rows'
  calls (how the rows were chosen). `dbg/f345.jl`: finding 345's probe (E-703).
- `rows-dbg/`: two rows of finding 354, not in the corpus (`ROWS=…/rows-dbg`).

## What changed

| | the rule as built (TraitWorld `ne7`) |
|---|---|
| finding 349 (09d616d) | **The raise rule at each split of a call** (`split_raise_rule!`): where Julia types another owner's call over a union, each split is typed by Julia's own inference at the split's types (`julia_rtx`, as the obligation's result is), and a split Julia types `Union{}` is read by the raise rule as a call whose every run raises: a `MethodError` among its exception types (or found by `raise_kind`) is a fault, a raise on purpose is none, what neither tells is not yet. The call's own result stays Julia's over the union |
| | **The splits** (`splits_of`): a union's members; a tuple's elements' (`Tuple{Union{A, B}}` is `Tuple{A}` or `Tuple{B}` at run time); a keyword call's named tuple (`NamedTuple{K, <:Tuple{…}}`, Julia's type of `(; k = y)`, at its tuple's splits). A concrete type with a union inside (`Vector{Union{…}}`) is one split. Past 64 splits: not yet |
| | **Where:** every branch of the call rule where Julia types another owner's call: an obligation at concrete types; the library's function at no open value; another owner's call at an open value (`other_owner_open_call`, the generalization's splits). The module's own function is read: Julia's own split infers each split's method in the engine's pass, and a split no method covers is a dispatch fault (`settled`), as before |
| | **The raise classifier** (`raise_kind`, `split_raise_kind`): inside a callee whose every run raises, a call Julia split reads the same way: a split no method takes or covers, or one Julia types `Union{}` with a no-method raise, makes the callee's raise a `MethodError` |
| finding 345 (fcf25c3) | **The check's cache owner and its frames' notes per world and per package checked** (`OWNER`, `NOTES`, keyed by the world and the root): a frame's faults are noted only where it is the checked package's own code, so a frame another package's check inferred in the same world holds none of this package's notes (Findings, 356) |

## Results, 2026-12-20

Compute nodes csp14c01 and csp14c02, QoS standby, 4 cores a job (the oracles 8), two to four jobs of this stage at a
time; each log's header names its node, load, julia and TraitWorld.

### E-701: the corpus, the new rows, the tripwire

`logs/rows-f1.log` (the bounds engine, TraitWorld fcf25c3; its last five lines), `logs/cls-ne7.txt` (each row's id,
expectation, verdict and class, as `../ne6/logs/cls-ne6.txt`); the new rows' three arms: `logs/rows-before-r2.log` (the
engine before this stage, 6243555), `logs/rows-present-r2.log` (the present check; run before the rows carried
`deviation`); `logs/rows-dbg-f1.log`, `logs/rows-dbg-present-f1.log` (finding 354's rows).

| | the bounds engine |
|---|---|
| rows that pass | **198 of 206**, 3 expected failures (N13, N14: T-200; Y6: C-184); refused must-pass rows F6A, F6B, P1, P2, YK, as at ne5 and ne6 |
| must refuse or report (166): by the bounds check, its own fault | **126** (ne6's 115 and the 11 new) |
| … by rule 10 after a "not yet" | 12, as at ne6 |
| … only as "not yet" | 6, as at ne6 |
| … by the library's other checks or the program's | 22, as at ne6 |
| **the tripwire** | **0 hits in 206 rows' processes**; frames read past both walks 0; the predicate's undecided answers 0 |

**The new rows** (`../must-refuse/rows/rx3*.jl`, `e7*.jl`; each must refuse but the `P` rows):

| row | the way | before (6243555) | the bounds engine | the present check |
|---|---|---|---|---|
| RX3 | the review's V3: `push!(::Vector{Int}, y)`, `y::Union{Int, String}` | accepted | **refused**: the split `push!(Vector{Int}, String)` raises a `MethodError` | accepted (T-208) |
| RX3B | the review's V3B: `v[1] = y` | accepted | **refused** (`setindex!` at `String`) | accepted (T-208) |
| E7A1 | through `convert`: a struct of an `Int` field built from `y` | refused (the own constructor read at each split) | refused | refused |
| E7A2 | `d["a"] = y` at `Dict{String, Int}` | accepted | **refused** | accepted (T-208) |
| E7A3 | a keyword call at a union of tuples: `reduce(+, t; init = 0)` | accepted | **refused** (the `Tuple{String, String}` split) | accepted (T-208) |
| E7A4 | a keyword's value a union: `reduce(+, (x, 1); init = y)` | accepted | **refused** (the named tuple's split `@NamedTuple{init::String}`) | refused |
| E7A5 | a union of three types (`Int`, `String`, `Symbol`) | accepted | **refused** (two splits) | accepted (T-208) |
| E7A6 | a union declared: a field `y::Union{Int, String}` | accepted | **refused** | accepted (T-208) |
| E7A7 | a union a loop's join makes | accepted | **refused** | accepted (T-208) |
| E7A8 | at an open value: `push!(::Vector{Int}, ::Union{T, String})` | accepted | **refused** (the generalization's split at `String`) | refused |
| E7A9 | a union inside a tuple argument: `reduce(+, (y, 1))` | accepted | **refused** (`Tuple{String, Int}`) | refused |
| E7P1 | every split returns: `push!(::Vector{Any}, y)` | passes | passes | passes |
| E7P2 | every split returns: `v[1] = y`, `d[y] = 1` at element types `Union{Int, String}` | passes | passes | passes |
| E7P3 | a split raises on purpose: `first(t)` at `Union{Tuple{Int}, Tuple{}}` (`ArgumentError`) | passes | passes | passes |
| E7P4 | a keyword call at a union of tuples and a three-type union, every split returning | passes | passes | passes |
| E7P5 | at an open value, every split returns: `push!(::Vector{Any}, ::Union{T, String})` | passes | passes | passes |

- **Before the fix: 10 of the 11 must-refuse rows accepted** (`grep -E '^(E7|RX)' logs/rows-before-r2.log`); after it,
  all 11 refused for their own reason, each by "every run of a split raises a `MethodError`"
  (`grep -A6 '^E7A\|^RX' logs/rows-f1.log`).
- **Against ne6 on the same julia** (`diff ../ne6/logs/cls-ne6.txt logs/cls-ne7.txt`): the same verdict and class in
  every earlier row; A4, already refused for its own reason, names one fault kind more (`nomethod`: `acc + conv(x)` at
  `conv(x)::Union{Int, String}`, the split `+(Int64, String)`, a `MethodError` at a `Float64` element). (ne6's file
  lacks Z5b, Z7n, Z8b, whose ids its pattern did not read; this stage's lacks `C-ok`.)
- **The present check** (`logs/rows-present-r2.log`): accepts RX3, RX3B, E7A2, E7A3, E7A5, E7A6, E7A7 (T-208); each
  carries `deviation = "T-208"` in the corpus, named in `known.txt`.

### E-702: `TableCore` and `ODECore`, and the precompile

`logs/cores-f1.log` (fcf25c3; `grep '^TableCore\|^ODECore\|^splits'`), `logs/vcores-ne6.txt`, `logs/vcores-ne7.txt`
(each entry's verdict, the stand-ins' numbers masked).

| core | pass | refused | not yet | tripwire | frames past both walks | undecided | warm per entry | against plain inference | ne6 (E-691) |
|---|---|---|---|---|---|---|---|---|---|
| `TableCore` | 10 | 4 | 7 | 0 hits, 141 frames, 147 statements at a stand-in | 3 | 0 | 2.14 ms (the pass alone 1.73) | 13.4 (10.9) | 2.14 ms, 13.4 |
| `ODECore` | 66 | 2 | 60 | 0 hits, 3,255 frames, 14,112 statements | 474 | 0 | 9.08 ms (9.18) | 93.6 (94.6) | 9.25 ms, 95.7 |

- **The same verdict per entry as ne6** (`diff logs/vcores-ne6.txt logs/vcores-ne7.txt`: none).
- **The rule per split, over both cores' eight checks:** 879 calls read at their splits, 2,763 splits read
  (`grep '^splits'`; the line's third number is the memo's size, every call type asked, split or not).
- **The faults' count by kind** (`grep 'faults by kind'`): `nomethod` 4 to 6 in `TableCore`, 307 to 378 in `ODECore`
  (each entry's faults, unique, summed over its entries); every other kind the same, "not yet" among them (no call past
  the 64 splits). Every new fault is in an entry already "not yet" or refused.
- **The new faults the log prints** (the first three per entry) are in two entries, each already "not yet" (finding 355): `TableCore`'s `addcolumn!` (`push!(t.names, name)`,
  `push!(t.cols, c)` read at `t.names` and `t.cols` each typed `Union{Vector{String}, Vector{Column}}`: the split
  `push!(Vector{Column}, String)`), `ODECore`'s `nlstage!` (`1:maxiters` read at `maxiters` typed as a union with
  `LinearSolver` and `Array{Float64}`).
- **Frames past both walks:** 474 in `ODECore` (ne6: 471): the same frames (finding 345, E-703) and 3 whose new split
  faults make them counted.

`logs/gt39-*-f1.txt` (`grep '^precompile'`; `grep '(bounds)'`), three runs per arm, each a process of its own, two to
three jobs of this stage on the node:

| core | arm | runs (s) | against plain as users get it | against plain with the engine compiled in | ne6 (E-692) |
|---|---|---|---|---|---|
| TableCore | plain, the library as users get it | 3.2, 3.2, 3.1 | 1 | | 3.0, 3.1, 3.1 |
| TableCore | present check | 11.1, 10.8, 11.0 | 3.5x | | 10.5 |
| TableCore | plain, the engine compiled in | 2.7, 2.8, 2.8 | | 1 | 2.6 |
| TableCore | **bounds engine** | **4.5, 4.5, 4.5** | **1.4x** | 1.6x | 4.2, 4.3, 4.2 |
| ODECore | plain, the library as users get it | 6.3, 6.5, 6.5 | 1 | | 6.3 |
| ODECore | present check | 59.7, 60.2, 60.8 | 9.4x | | 56.7 to 57.4 |
| ODECore | plain, the engine compiled in | 6.5, 6.5, 6.5 | | 1 | 6.1 to 6.4 |
| ODECore | **bounds engine** | **15.7, 15.6, 15.6** | **2.4x** | 2.4x | 14.0 to 14.3 |

- **The rule's cost at the precompile:** `ODECore`'s check 6.2 to 6.3 s, of which compiling 3.8 to 3.95 s (ne6 5.21 to
  5.37 s, 3.10 to 3.23 s): about 1 s more, 0.7 s of it Julia's compile time. Not profiled; what the rule adds at a
  package's first check is Julia's own inference of each split's signature (`julia_rtx`, cached for the process).
  `TableCore`'s check 1.37 to 1.39 s. The warm check (the table above) does not change.
- The arms that compile no `bounds.jl` (plain as users get it, the present check) measure the node: 3 to 5 % slower than
  at ne6.

### E-703: finding 345's probe

Below, "Finding 345".

### The oracles

`../oracle-runs/ne7-quick/summary.md` (julia d6bdd51ceb, TraitWorld fcf25c3, the library as users get it: the engine
not compiled in); `logs/oracles-quick.stdout` (the first run), `logs/oracles-quick-2.stdout` (again, with `known.txt`'s
record line for T-208):

| oracle | verdict |
|---|---|
| corpus | **KNOWN**: 189 of 206 pass with the present check, 17 expected failures, each a known deviation: ne6's ten and the seven rows of T-208 |
| gates | **KNOWN(289)**: 173 of 174, n75 (open issue 289) |
| record | **KNOWN(299, 308, T-207, T-208)**. The first run had one unexpected line: the present check's record on row E7A3, which it accepts (T-208), has Julia's code below the module's keyword call making a generic call (`mapfoldl_impl` at the split `reduce(+, ::Tuple{String, String}; init = 0)`, the split the engine refuses). Its line in `known.txt` names T-208 |
| sagc | PASS (no C file differs) |

**The stop rule did not fire:** the wrong acceptance closed at a rule of the engine's own (each split typed by Julia's
own inference at the split's types, read from the `AbstractInterpreter`); no answer at a stand-in that no override
reaches was needed.

## Finding 345: which call infers the frames, and what they can make wrong (E-703)

`logs/f345-r2.log` (`dbg/f345.jl`: one check of `ODECore`; TraitWorld 6243555 with this stage's first edit, not yet
committed, `+dirty`). In that process alone the engine's
`note_frame!` also keeps the frame that asked for each frame (Julia's call stack of inference) and the statement it was
at; `trace` reports only the frames read past both walks.

- **158 frames past both walks** in one check (`grep '^ODECore: '`; 471 to 474 over the cores' four checks). Each
  asked for by (`grep -A200 '^=== by the asking'`, the counts summed by the statement's information):
  - **76 by a call typed by its contract or its declaration** (the statement's information `DeclaredResultInfo`): an
    operation's call at a value typed by its set, or a declared function's call. Julia's compiler records no edge for
    such a call (`add_edges_impl(::Vector{Any}, ::DeclaredResultInfo) = nothing`, `Compiler/src/stmtinfo.jl`): the
    declaration types the call, and the callee is never read for its result. The frames inferred under it are the
    traits' default methods and the members' methods at `::Any` and at the generalization's variables
    (`event_initialize!(::Any, Vector{Opaque{…}}, Float64, ::Any)`, the callbacks' constructors at `Callable`'s bound).
  - **59 by an ordinary call** (`MethodMatchInfo`, `ConstCallInfo`) inside a frame that is itself past both walks: the
    edge is there, from a parent no walk reaches.
  - **22 at a frame's `return`** (no call information): inferred while the asking frame was at its end.
  - 1 with no asking frame.
- **No wrong acceptance within a package's check:**
  - Every frame a check infers is inferred in one entry's pass, the first that asks for it. That pass reads the frame's
    faults whatever reaches it (`st.pass`, the second walk of `reach_notes`), so that entry is refused, and the package:
    `record_result!` sets `PASSED` from every verdict of the one check at the module's end.
  - `READ` discharges an obligation only where the package passed (`passed(fm)` is asked first in the obligation's
    rule). A passed package has no such frame with a fault.
  - A later entry that reaches the frame only from the cache is an entry of the same check, or of a later check of the
    same package in the same world (a submodule's end, then its package's): the package's entries include its
    submodules' (`_package_methods` walks them), so their verdicts are read from the verdict cache, refused.
  - A method reached only through such a frame enters `READ` only with a fault (the second walk pushes a frame only where
    it noted one), which refuses. `READ` is never wider because of them; an obligation on such a method is refused as
    "not read".
- **A wrong acceptance across packages, of the same pattern, fixed at its rule** (finding 356, reasoned, not probed): the
  owner and the notes were kept per world for every package. One method's definition can change the entries of
  several packages, and each is checked again in the same world (`_package_check_edit`, `check_edit` per module). A frame
  of package P that Q's check inferred there was noted from Q's view: not Q's own code, so no fault noted. P's check
  then reached it cached, by an edge, and read no fault. Now each package's check has its own owner and notes
  (fcf25c3): P infers the frame again under its own owner.

## Findings

| ID | finding | its case | state |
|---|---|---|---|
| 349 | (the review of ne6's) A `MethodError` at one split of a union inside Julia's code, accepted: the raise rule read a call whose every run raises, never a split of it | E-701: RX3, RX3B, E7A2 to E7A9 accepted before (`logs/rows-before-r2.log`), refused now (`logs/rows-f1.log`) | **fixed** (09d616d): the raise rule at each split, at every branch of the call rule where Julia types another owner's call |
| 345 | (ne6's) Frames the pass infers that no edge reaches | E-703, `logs/f345-r2.log` | **located**: under a call typed by its contract or declaration (`DeclaredResultInfo`, which records no edge), and below such frames. No wrong acceptance within a package's check (Finding 345, above); across packages, 356 |
| 354 | The engine types a call over a union by Julia's result at the whole union, one lookup with Julia's limit for the call (`max_methods`) applied to all its methods together; Julia splits such a call (up to 4 splits, each split's methods within the limit) and joins the splits' results. A call whose union's methods together pass the limit is `Any` for the engine and settled for Julia: `length(string(y))` at `y::Union{Int, Float64, Bool}` is refused as left to dispatch (`length(::Any)`); the present check accepts it. A false refusal. Proposal: the result as the join of the splits' results where Julia splits the call (the splits the raise rule reads already) | `rows-dbg/x1_three_union_string.jl` (`logs/rows-dbg-f1.log`, `rows-dbg-present-f1.log`). Row X2 (a keyword's union value, every split returning): the engine accepts the package, the program's check (`fully_typed`) refuses it, the present check refuses the package | recorded, waiting |
| 355 | The rule reads the engine's own unions, so a split no run takes is refused where the engine types a place wider than Julia: `TableCore`'s `addcolumn!` reads `t.names` and `t.cols` each as `Union{Vector{String}, Vector{Column}}` (a field read typed as the union of the struct's fields), and `push!(Vector{Column}, String)` is refused; `ODECore`'s `nlstage!` reads `maxiters` as a union with `LinearSolver` and `Array{Float64}`. Both entries were already "not yet"; no verdict changes. The same holds for two unions whose values go together (the rule reads each pair, as Julia's own split does). Which rule types those field reads wider is not located | E-702, `logs/cores-f1.log` (`grep -A3 '^addcolumn!\|^nlstage!'`) | recorded, waiting |
| 356 | The check's cache owner and its frames' notes were kept per world for every package. One method's definition can change the entries of several packages, each checked again in the same world (`check_edit` per module). A frame of P that Q's check inferred there was noted from Q's view (not Q's own code: no fault noted), and P's check read it cached, by an edge, with no fault: a wrong acceptance across packages, reasoned from the code, not probed | Finding 345, above; `src/bounds.jl` (`OWNER`, `NOTES`, `notes_of`) | **fixed** (fcf25c3): the owner and the notes per world and per package checked |
| T-208 | The present check (the library as users get it) accepts a `MethodError` at one split of a union inside Julia's code: 349's pattern in the present check | E-701, `logs/rows-present-r2.log`: RX3, RX3B, E7A2, E7A3, E7A5, E7A6, E7A7; `../../tools/oracles/known.txt` | recorded, waiting |

- Not numbered: the raise classifier's reading of a split call inside a callee whose every run raises
  (`split_raise_kind`) is reasoned, not probed: no function of Julia's of that shape was found (as the review of ne6's
  note on `raise_kind`).
- The reach of the rule is one call: a `MethodError` raised on some runs only, deeper in Julia's code, stays unread, as
  the design's obligation says (`convert(Vector{Int}, ::Vector{String})` raises only at a vector that is not empty;
  Julia's result is `Vector{Int64}`, `dbg/probe_splits2.jl`).

## Rule choices

Each marked **mine** (made while building; the decision log waits for the catch-up).

| the choice | what users see |
|---|---|
| **The raise rule at each split** (mine): where Julia types another owner's call over a union, each split is typed by Julia's own inference at its types, and a split Julia types `Union{}` is read by the raise rule (a `MethodError` a fault, a raise on purpose none, what neither tells not yet). The call's own result stays Julia's over the union | `push!(::Vector{Int}, ::Union{Int, String})`, `v[1] = y`, `d[k] = y` refused; `first(t)` at `Union{Tuple{Int}, Tuple{}}` (an `ArgumentError` on purpose) passes; a split that returns is never read further |
| **What a split is** (mine): a union's members; a tuple's elements' (a tuple's type at run time is its elements'); a keyword call's named tuple at its tuple's splits. A concrete type with a union inside (`Vector{Union{Int, String}}`) is one split. Past 64 splits: not yet | a union inside a tuple argument or a keyword's value is read as a union argument is; a call over more than 64 combinations is refused as "not yet" (none on the corpus or the cores) |
| **Where** (mine): an obligation at concrete types, the library's function, another owner's call at an open value (the generalization's splits). Not a declared function's call: its declaration types the call, and its package's check read its methods. The module's own function: read at each split by Julia's own split, as before | the same rule wherever another owner's code is typed by Julia |
| **The raise classifier reads a split call** (mine): inside a callee whose every run raises, a split no method takes or covers, or one Julia types `Union{}` with a no-method raise, makes the raise a `MethodError` | a callee that always raises, but by a `MethodError` at one split before its `error(…)`, is refused |
| **The check's code and notes per package checked** (mine): the cache owner and the frames' notes keyed by the world and the package's root | none on one package's check; where one definition changes several packages' entries, each package's frames are inferred again under its own owner |

## What is left

- Findings 354, 355 and T-208; 344, 346, 350 and T-207 as before; open issues 332, 333, 319 to 324 as before.
- The review of the stage. With 349 closed, no known wrong acceptance of the engine is left: the question of switching
  it on is the user's (open issues Q-5).
