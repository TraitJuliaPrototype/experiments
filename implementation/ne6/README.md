# ne6: the review of ne5's fixes, at the rule (E-690 to E-693)

Move 2's sixth stage ([the engine's design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md) §2, §3, §5; design
branch `ne6-writeup`): the findings of [the review of ne5](../../../writeup/reviews/2026-12-20-ne5.md) fixed at the rule
each comes from, not per row.

- **julia** `ne5-review` d6bdd51ceb (`wt/ne5r-julia`, read only): `next` 0d77133d45 (with stage w316) merged with
  `ne4-review`'s `conditional_change`, the merge candidate of the review of ne5. No change.
- **TraitWorld** `ne6` (`wt/ne6-tw`, off `ne5` 333f358): `src/bounds.jl`. Measured head: named in each log's header.
- **The setting:** `common.sh` (as `../ne5/common.sh`, with `JT`, `LIB` and `DEPOT` of this stage; `SETTING` exported, so
  that a log's header names the arm it ran). `SETTING=on` (the default) stacks `prefs-on/`: the engine compiled in, the
  engine of every module's end.

## How to run

```
tools-local/onnode.sh -c 4 -t 1:55:00 -m 24G -- bash wt/ne6-exp/implementation/ne6/rows.sh <label> [row prefixes…]
  ROWS=<dir>                 the rows (default ../must-refuse/rows: the corpus)
  RUNNER=$PWD/ctl_holds_ne5.jl  the tripwire's control: ne5's entry predicate restored in the process (ne5_holds.jl)
  SETTING=off                the present check (the library as users get it)
tools-local/onnode.sh -c 4 -t 0:58:00 -m 24G -- bash wt/ne6-exp/implementation/ne6/cores.sh <label>   # cores.jl
  RUNNER=ctl_cores_ne5.jl    the same control over the cores
tools-local/onnode.sh -c 4 -t 0:58:00 -m 24G -- bash wt/ne6-exp/implementation/ne6/cores-ne5.sh <label> tablecore odecore   # ne5's engine, the cost's control
tools-local/onnode.sh -c 4 -t 1:55:00 -m 24G -- bash wt/ne6-exp/implementation/ne6/gt39.sh <label>    # ../fts3/gt39.jl
tools-local/onnode.sh -c 4 -t 0:50:00 -m 24G -- bash wt/ne6-exp/implementation/ne6/n36.sh <label>
LIB=wt/ne6-tw DEPOT=wt/ne6-depot-oracles wt/ne6-exp/tools/oracles/oracles.sh wt/ne5r-julia ne6-quick --quick
```

- `corpus.jl` is `../ne5/corpus.jl` with, after each row, the frames the pass inferred whose faults neither walk of the
  verdict reaches (`past the edges`) and the entry's predicate's undecided answers. `cores.jl` the same over a core.
- `ctl_holds_ne5.jl`, `ctl_cores_ne5.jl`: ne5's predicate (`ne5_holds.jl`, its text at 333f358) defined over the
  engine's in the process; the engine's source is not changed.
- The corpus (`../must-refuse/rows/`) gains the review of ne5's 15 rows as `rv*.jl` (ids `RV1` to `RV7E`: the corpus has
  rows `R1`, `R2` of its own) and this stage's 12 variants `e6*.jl`. RV2, RV2B carry `deviation = "T-205"` and RV6
  `"T-206"`: the present check accepts them (the review's E-683); `../../tools/oracles/known.txt` names them.
- `rows.sh` is restartable: a row whose output ends its run is not run again after a preemption.
- `dbg/`: the stage's debugging scripts (Julia's exception types, `exct.jl`; the raise classifier's frames, `raise.jl`;
  row E6A4's refusal in full, `e6a4.jl`; a profile of `TableCore`'s warm check, `prof_tablecore.jl`).

## What changed, by finding of the review

| finding | the rule as built (TraitWorld `ne6` 36112bd, 6243555) |
|---|---|
| F1 (339) | **The entry's predicate denies by default** (`holds`, `holds_standin`, `holds_val`): three answers, "none" only where it read in full; a constant's fields and elements read at any depth and length (a cycle once), a type's value parameter (a tuple of types) read as a constant, a `Vararg`, a union's members side by side; "holds" at a nesting past 256, a constant of more than 100,000 objects, an object with no fields to read, a lattice element of a kind it does not know (`UNDECIDED_N` counts them); the memo keeps only answers read in full. A module, a symbol, a string, a type's name and a method hold none. **The generalization and the substitution keep no stand-in:** a part they cannot rewrite (a value parameter that holds one, a variable's bound that holds one, a type past the limit) becomes a fresh variable under `Any` (`_cutvar`), or the arm is not yet |
| F4 (341) | **The tripwire reads with a predicate of its own** (`trip_holds`): a walk of every object a type, a lattice element or a constant reaches, with no limit and its own memo. At a statement the entry marked `:nostandin`, it reads again the types the entry read (kept with the mark, `mark_none!`) and the statement's result, past the fresh stand-ins a settled own call reads its abstract places at (open issue 325's rule, `st.tabs.placed`); at a statement no rule marked, its result and its operands' types (a slot's at the statement: its block's entry types and the assignments before it) |
| F5 (340) | **One other-owner rule at an open value** (`other_owner_open_call`) for an undeclared function of a known owner and for a callee of no known owner: Base's default `getproperty`; the "not yet" functions; the module's code given to it; a generated method; whose code (the callee's owner, or each method's under the bound, Julia's and not the library's); a bound no method covers; an ambiguity under the bound; the residual typed at the bound; the raise rule |
| F2 (340) | **The raise rule** (`raise_rule!`, `raise_checked`) wherever Julia types another owner's call: an obligation at concrete types, its every-constant case, the library's function at concrete types, a residual at an open value. Where the result is `Union{}`: a `MethodError` among Julia's exception types is a fault; none, a raise on purpose; an exception type wider than its exceptions (`Any`) is read from Julia's own inference of each method that may take the call (`raise_kind`: each statement typed `Union{}`, a call no method takes or covers, `throw` or `rethrow`, or a call that raises in turn, to depth 8); what neither tells is not yet. Rule 10 reads every entry (`rt <: drt`, `Union{}` within) |
| F3 (341) | **`Core.finalizer(f, x)` is a call of `f` at `x`'s type** (`finalizer_call`), through the entry, its call's information the statement's, so that its frames are reached by edges. **The verdict accounts for every frame the pass inferred** (`note_frame!`, `reach_notes`): Julia's edges and what a `FinalizerInfo` names; an operation's split's candidates (`SplitCallInfo`, no edge: the contract types the call) kept apart; any other frame the pass inferred with faults is read too and counted (`UNREACHED`) |
| F6 | At a module's end the rule-10 pending list is taken (`_take_pending!`) and each of its methods checked as an entry (`check_at_end`) |
| F7 (344) | Recorded (Findings) |
| F10 | `../ne5/README.md` corrected (the precompile factors against which plain; the off arms' log headers, with `../ne5/gt39.sh` and `n36.sh` now exporting `SETTING`; `TableCore`'s per-entry ratio; the tripwire's control log's tree). The design repository's copies wait for the catch-up (the design documents are paused) |
| found while building | The corpus oracle's row pattern (`../../tools/oracles/oracles.sh`, `^[A-Z]+[0-9]+[a-z]* `) read no row whose id has a capital after its digits (ne5's `E5B2`, this stage's `E6A1`, `RV2B`): such a row's `FAIL` went unseen. Now a row's line is any id followed by its `must` |
| found while building | The knobs `FTA2_TRACE` and `FTA2_PROGRESS` were read when the library's image was written and stayed in it: an image compiled in a traced process traced in every later process (this stage's first final runs did; deleted and run again). Now read at each check (6243555) |

## Results, 2026-12-20

One compute node (csp14c01), QoS standby, 4 cores a job, three or four jobs of this stage on the node, its load 60 to 72
of 128 (each log's header). julia d6bdd51ceb; TraitWorld 6243555 (each log's header), but where named.

### E-690: the corpus, the review's rows, the tripwire and its control

`logs/rows-r1.log` (the bounds engine; the last five lines), `logs/rows-present-r1.log` (the present check, the 27 new
rows), `logs/rows-ctlne5-r1.log` (ne5's predicate restored), `logs/cls-ne6.txt` (each row's id, expectation, verdict and
class, as `../ne5-review/logs/cls-next.txt`).

| | the bounds engine |
|---|---|
| rows that pass | **182 of 190**, 3 expected failures (N13, N14: T-200; Y6: C-184); refused must-pass rows F6A, F6B, P1, P2, YK, as at ne5 |
| must refuse or report (155): by the bounds check, its own fault | **115** |
| … by rule 10 after a "not yet" | 12, as at ne5 |
| … only as "not yet" | 6: Q7, Q8, E5B2 (open issue 333), E5E3 (319), RV7 (`Base.finalizer` given the module's code), E6B2 (`setproperty!` at an open value, Julia's result at the bound not concrete) |
| … by the library's other checks or the program's | 22 (ne5's 21, and E6A4: rule 6 refuses a `Union` in a declared signature) |
| the review's 15 rows | **every one refused**: 14 by a fault of its own (RV1 to RV3: `convert(Int64, String)`; RV7B: the raise rule, through Julia's inference of `setproperty!`; RV7C: the raise rule, `MethodError`; RV7D: the finalizer's call, `+(Int64, String)`), RV7 only as "not yet" |
| the stage's 12 variants | the 8 that must be refused refused (E6A1 to E6A3, E6B1, E6C1, E6C2 by a fault of their own; E6B2 "not yet"; E6A4 by rule 6); E6P1 to E6P4 pass (`error("…", x)` in a branch; `throw(ArgumentError(…))`; a type 13 deep read in full; an own function given to `Core.finalizer`) |
| **the tripwire** | **0 hits in 190 rows' processes**; frames read past both walks 0; the predicate's undecided answers 0 |

- **Against ne5 on the same julia** (`diff ../ne5-review/logs/cls-next.txt` with `logs/cls-ne6.txt`, the 163 rows): the
  same verdict and class in every row; four rows already refused for their own reason name one fault kind more (H1, V2,
  X7: an ambiguity under the bound at `convert(::Type{S}, …)`; Z8: the raise rule).
- **The present check** (`rows-present-r1.log`): 24 of 27 pass; RV2, RV2B (T-205) and RV6 (T-206) its expected failures;
  every `E6` row as it must. No new wrong verdict of the present check (its record of calls: T-207).
- **The tripwire's control** (`rows-ctlne5-r1.log`, ne5's entry predicate in the process): **11 hits in 9 rows: RV1,
  RV1B, RV1C, RV1D, RV2, RV2B, RV3, E6A2, E6P3**, each the statement ne5's predicate saw at no stand-in (`grep '^  tripwire
  hit'`); each row then refused as "not yet" (E6P3, which must pass, so). E6A1, E6A3 and E6A4 have no hit: ne5's engine
  refuses them on other grounds there too (the table's `apply_type`; Julia's `isa` with a `Vararg` does not fold; rule 6).

### E-691: `TableCore` and `ODECore`

`logs/cores-r1.log` (6243555), `logs/cores-ne5-r1.log` (ne5's engine 333f358, the same job, after it),
`logs/cores-ctlne5-r1.log` (ne5's predicate restored), `logs/vcores-ne6.txt`; `grep '^TableCore\|^ODECore'`.

| core | pass | refused | not yet | tripwire | frames past both walks | undecided | warm per entry | against plain inference | ne5, the same job |
|---|---|---|---|---|---|---|---|---|---|
| `TableCore` | 10 | 4 | 7 | 0 hits, 141 frames, 147 statements at a stand-in | 3 | 0 | 2.14 ms (the pass alone 1.76) | 13.4 (11.0) | 2.20 ms, 13.5 (1.46, 8.9) |
| `ODECore` | 66 | 2 | 60 | 0 hits, 3,255 frames, 14,112 statements | 471 | 0 | 9.25 ms (9.42) | 95.7 (97.4) | 10.01 ms, 100.1 (9.92, 99.3) |

- **The same verdict per entry as ne5** on the merge candidate (`../ne5-review/logs/cores-next-r1.log`, stand-in numbers
  masked: no difference).
- **The cost of the stage's predicates:** within the node's noise on both cores (ne5 and ne6 run one after the other in
  one job). The tripwire reads more statements at a stand-in than ne5's (14,112 against 10,752 in `ODECore`): its own
  predicate reads the types the entry read and a slot's type at the statement.
- **The control over the cores** (`cores-ctlne5-r1.log`): 0 hits; ne5's predicate misses no stand-in the cores hold.
- **Frames past both walks** (finding 345): `logs/cores-trace-r1.log` (`FTA2_TRACE=1`, `grep '^\[unreached'`, the
  first 400): `ODECore`'s callbacks' methods (`condition`, `event_condition`, `step_event_condition!`,
  `step_event_initialize!`, `vector_event_*`) at `::Any` and at generalized arguments, inferred in the pass and named by
  no edge and no split's candidates; 384 of 400 cached under the check's owner. Their faults (`nomethod`, `dispatch`) are
  read by the verdict; no entry's verdict changes. `TableCore`: `numsummary` at `Compiled{<:Column}`, 16 `dispatch`
  faults, once per check.

### E-692: the precompile

`logs/gt39-*-r1.txt` (`grep '^precompile'`; the off arms on 36112bd, which compile no `bounds.jl`; the on arms on
6243555), three runs per arm, each a process of its own, four jobs of this stage on the node:

| core | arm | runs (s) | against plain as users get it | against plain with the engine compiled in | ne5 (E-677) |
|---|---|---|---|---|---|
| TableCore | plain, the library as users get it | 3.0, 3.1, 3.1 | 1 | | 3.1 |
| TableCore | present check | 10.5, 10.5, 10.5 | 3.4x | | 10.7 to 11.1 |
| TableCore | plain, the engine compiled in | 2.6, 2.6, 2.6 | | 1 | 2.7 |
| TableCore | **bounds engine** | **4.2, 4.3, 4.2** | **1.4x** | 1.6x | 4.2 to 4.4 |
| ODECore | plain, the library as users get it | 6.3, 6.3, 6.3 | 1 | | 6.3 |
| ODECore | present check | 57.3, 56.7, 57.4 | 9.1x | | 58.9 to 60.1 |
| ODECore | plain, the engine compiled in | 6.1, 6.4, 6.3 | | 1 | 6.4 |
| ODECore | **bounds engine** | **14.3, 14.0, 14.2** | **2.2x** | 2.3x | 14.1 to 14.5 |

- The check's own line in `ODECore`'s process (`grep '(bounds)'`): 5.21 to 5.37 s, of which compiling 3.10 to 3.23 s
  (ne5 5.41 to 5.48 s, 3.11 to 3.15 s).

### E-693: the checks

| check | result | where |
|---|---|---|
| gate n36 | **passes with the engine off** (`OUTSIDE 0` of 529, `STATIC OK`); compiled in `OUTSIDE 122` of 1,096 (ne5 112 of 1,079; open issue 323) | `logs/n36-off-r1.txt`, `logs/n36-on-r1.txt` |
| the oracles, `--quick` (julia d6bdd51ceb, TraitWorld 6243555, the library as users get it) | **corpus KNOWN**: 180 of 190 pass, 10 expected failures, each a known deviation of the present check (RV2, RV2B: T-205; RV6: T-206; and ne5's seven); **gates KNOWN(289)**: 173 of 174, n75 (open issue 289); n130 to n132 pass on this julia (their exceptions in `known.txt`, open issue 316's, now match nothing); **record KNOWN(299, 308, T-207)**: the four new lines are the present check's record on rows E6C1, E6C2, RV7, RV7D (T-207) | `../oracle-runs/ne6-quick/summary.md`; `logs/oracles-quick.stdout` (the first run: the record's four lines unexpected), `logs/oracles-quick-2.stdout` (the corpus oracle again after its row pattern's fix, and `known.txt`'s T-207) |

**The stop rule did not fire:** every wrong acceptance of the review closed at a rule of the engine's own, held from the `AbstractInterpreter`; no native answer at a stand-in that no override reaches was found.

## Findings

| ID | finding | its case | state |
|---|---|---|---|
| 339 | The engine's test for a stand-in answered "none" where it could not read further (a constant's fields, a type past depth 12 and its memo, a tuple longer than 32; also a value parameter, a `Vararg`, a union's members counted as depth), and the generalization kept a stand-in past its depth and in a `UnionAll`'s body | [the review of ne5](../../../writeup/reviews/2026-12-20-ne5.md) F1; here E-690 (RV1 to RV3, E6A1 to E6A3) | fixed (36112bd): refused; the tripwire's control finds each |
| 340 | At concrete types, Julia's `Union{}` for another owner's call made the module's code dead (R7B, R7C); a callee of no known owner lacked two of the other-owner rules | the review of ne5 F2, F5; here E-690 (RV7B, RV7C, E6B1, E6B2, E6P1, E6P2) | fixed: the raise rule, one other-owner rule |
| 341 | `Core.finalizer` recorded no edge, so the finalizer's faults were never read (R7D); the tripwire read the entry's own predicate | the review of ne5 F3, F4; here E-690 (RV7D, E6C1, E6C2, E6P4; the control) | fixed: the finalizer a call of `f`; the tripwire's own predicate |
| 344 | A package's verdict in its image reads plain Base, a session's the build's replacements of Base: `_build_base()` defines nothing while a package precompiles (`src/buildbase.jl`). Proposal: the replacements as an overlay method table of the check's interpreter in every process, read without defining a method in the world | the review of ne5 F7 (reading) | recorded, waiting |
| 345 | Frames the pass infers that neither Julia's edges nor an operation's split's candidates reach: `ODECore`'s callbacks' methods at `::Any` and at generalized arguments (471 over its four checks), `TableCore`'s `numsummary` at `Compiled{<:Column}`. The verdict now reads them (no entry's verdict changes); which call's information infers them with no edge is not located, and one cached before an entry's pass is read only through a walk | E-691, `logs/cores-trace-r1.log` (`grep '^\[unreached'`) | recorded, waiting |
| T-207 | The present check's record of calls (the library as users get it) does not reach a frame the module's code gives to a finalizer (`Core.finalizer`, `Base.finalizer`): its reader finds the verifier's fault in that frame outside the record's reach (rows E6C1, RV7, RV7D), and the record calls `Core.finalizer` settled where the verifier finds it unresolved (E6C2). The present check refuses each row. The same pattern as 341 in the present check | E-693, `../oracle-runs/ne6-quick/summary.md` (record); `../../tools/oracles/known.txt` | recorded, waiting |
| 346 | A value type parameter built from the variable (`Val{(T, 1)}`) is refused: Julia's `apply_type` at the stand-in answers `Union{}` where at the generalization it returns, a fault of the table ("raises at the stand-in"). Porting cost for code that makes such a type | E-690, row E6A1 (`grep '^E6A1' logs/rows-r1.log`) | recorded, waiting |

- The review's F6 (the rule-10 pending list) and F10 (four wrong copies): fixed here (What changed). F8, F9, F11: no
  action. T-208 is not used. The present check refuses every row this stage adds.

## Rule choices

Each marked **mine** (made while building; [the decision log](../../../writeup/record/decisions.md) §19 waits for the
catch-up).

| the choice | what users see |
|---|---|
| **The raise rule** (mine): where Julia types another owner's call `Union{}` (every run raises), a no-method raise (a call no method takes or covers inside it, a `convert` the lowering inserts among them) is a fault of the module's code; a raise on purpose (`throw`, `rethrow`, `error`, an exception's constructor thrown) is none (the fully typed design's rule 7). Julia's exception type of the call decides where it names its exceptions; where it is wider (`Any`: `error("…", x)` builds its message with `string`; `setproperty!` finds a field by a `Symbol`), Julia's own inference of each method that may take the call is read (`raise_kind`, to depth 8). A `MethodError` is a fault however it is raised (a `throw(MethodError(…))` says "no method" too). A builtin's own error (`TypeError`, a field not found), a foreign call, a recursion: not yet. The same rule at concrete types and at an open value | `c.n = "unset"` at `n::Int`, `push!(::Vector{Int}, "one")`, `v[1] = "one"` refused; `error("…", x)`, `throw(ArgumentError(…))` in a branch pass; a raise the rule cannot classify refuses as "not yet" |
| **The entry's predicate denies by default** (mine): "holds" at every limit, read as a stand-in by every rule; a module, a symbol, a string, a type's name and a method hold none (a stand-in has no binding; a type's name's and a method's caches are no value the code computes with) | a call at a constant past the limits (deeper than 256, more than 100,000 objects) is typed by the engine's rules, which may refuse it; none on the corpus or the cores (0 undecided answers) |
| **The generalization widens at a part it cannot rewrite** (mine): a fresh variable under `Any` | a lookup or a test there is answered for more types: a refusal or "not yet", never a fold |
| **`Core.finalizer(f, x)` is a call of `f` at `x`'s type** (mine), typed by the call rule (the module's function read, another owner's an obligation). `Base.finalizer` given the module's code stays "not yet" | the finalizer's body is checked; `Core.finalizer(close, x)` at a type `close` has no method for is refused |
| **The verdict reads every frame the pass inferred but an operation's split's candidates** (mine): the contract types such a call, and each candidate is a member's method checked as an entry of its own | a fault in a frame no edge reaches refuses the entry (finding 345) |
| **An ambiguity under the bound is a fault** at another owner's call at an open value (mine), for an undeclared function as for a callee of no known owner | four corpus rows already refused name it (H1, V2, X7: `convert(::Type{S}, …)`) |
| **The rule-10 pending list's methods are checked as entries** at a module's end (mine) | a method of a declared function defined while the module was open is judged by the engine, as the present check judges it |

## What is left

- Findings 344 to 346 and T-207; open issues 332 (the tripwire as a gate in force), 333, 319 to 324 as before.
- The review of the stage.
