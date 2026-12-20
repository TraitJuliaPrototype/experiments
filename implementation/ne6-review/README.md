# ne6-review: the review of move 2's sixth stage (E-696, E-697)

The review of stage ne6, the fix of the review of ne5's findings ([the review](../../../writeup/reviews/2026-12-20-ne6.md),
design branch `ne6-review`). Code and probes only: the design documents are paused, so no registry rows; the findings
are below.

- **julia** `ne5-review` d6bdd51ceb (`wt/ne5r-julia`, read only), the stage's.
- **TraitWorld** `ne6` 6243555 (`wt/ne6r-tw`, read only); the fixes in 36112bd.
- **The setting:** `common.sh` (as `../ne6/common.sh`; `SETTING` exported). `SETTING=on` (the default) stacks
  `../ne6/prefs-on/`: the engine compiled in, the engine of every module's end. A depot of its own, `wt/ne6r-depot`.

## How to run

```
tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne6r-exp/implementation/ne6-review/rows.sh <label> [row prefixes…]
  ROWS=<dir>          another directory of rows (../ne5-review/rows: the review of ne5's rows as written)
  RUNNER=ctl_lat.jl   the review's own control of the tripwire: the entry reads a PartialStruct by its type alone
  SETTING=off         the present check
tools-local/onnode.sh -c 4 -t 1:30:00 -m 60G -- bash wt/ne6r-exp/implementation/ne6-review/v1_alone.sh <label>
batch1.sh: the runs of E-696, in order
```

- `rows/`: the review's rows in the corpus's format (`v*.jl`), each run in a process of its own by `../ne6/corpus.jl`
  (after each row: the tripwire, the frames read past both walks, the predicate's undecided answers). A must-refuse
  row's `:holds` check runs the entry: `false` where it raises at run time.
- `ctl_lat.jl`: redefines the entry's `_holds_lat` in its own process (a `PartialStruct` read by its type, not its
  fields), then `../ne6/corpus.jl`. The engine's source is not changed.
- `v1_alone.sh`: row V1 alone with Julia's peak memory, after the same module in plain Julia with no check.

## Results, 2026-12-20

One compute node (csp14c01), QoS standby, 4 cores a job, the node's load 44 to 66 of 128 (each log's header).

### E-696: the rows (questions 1 and 3)

`logs/rows-ne5rows-r1.log` (the review of ne5's 15 rows as written), `logs/rows-r1.log` (this review's rows, the bounds
engine), `logs/rows-present-r1.log` (the present check), `logs/rows-ctllat-r1.log`, `rows-ctllat-r2.log` (the control).

| row | what | bounds engine | present check |
|---|---|---|---|
| R1 to R7E (15) | the review of ne5's rows, as written | **every one refused**, 14 for their own reason, R7 only as "not yet" (`Base.finalizer` given the module's code); 0 hits, 0 frames past both walks, 0 undecided | – |
| V1 | `x isa D300{Int}` at `x::D300{T}`, 300 `Vector`s: past the predicate's depth (256) | **the process killed out of memory** (job limit 24 GB, four rows at a time; `exit 137`); see E-697 | killed the same |
| V2 | `(T, BIG) === (Int, BIG)`, `BIG` 100,001 `Ref`s: past the predicate's budget | refused, `convert(Int64, String)`; 6 undecided answers | refused |
| V3 | `push!(v::Vector{Int}, y)`, `y::Union{Int, String}` (`"one"` at `x > 0`) | **accepted; `v3(1)` raises a `MethodError`** | **accepted** |
| V3B | `v[1] = y`, the same `y` | **accepted; raises** | **accepted** |
| V4 | `Core.finalizer` through an own wrapper, the finalizer `c.n + "one"` | refused, `+(Int64, String)` | refused |
| V5 | `c.m` at a struct with field `n` only: a `FieldError` at every run | accepted; raises | accepted |
| V5B | `y::Int` at `y::String` in the module's code: a `TypeError` at every run | accepted; raises | accepted |
| V6 | `Tag6(T, n) === Tag6(Int, n)`, the type object in a `PartialStruct`'s field only | refused, `convert(Int64, String)` | refused |
| V7 | a misspelt name, `lenght(v)` | refused, `convert(Int64, Any)` left to dispatch | refused |

- **The review's own control of the tripwire** (`ctl_lat.jl`, a blind spot ne5's predicate did not have): V6 1 hit, at
  the `===` the entry saw at no stand-in (`holds: PartialStruct(Tag6, …, Any[Const(Opaque{1}), Int64])`), then refused
  with a "not yet" among its faults. RV1, RV1B, RV1C, RV1D, E6A2, Q18, RS5: 0 hits (their stand-ins are not only in a
  `PartialStruct`'s field), each refused for its own reason.

### E-697: row V1 alone

`logs/v1-r2.log`: **plain Julia with no check, the same module, is killed out of memory** (60 GB, `exit 137` after
386 s) compiling and running `v1(D300{Int}())`. The row's own arms were then cancelled (`v1-r1.log`: an earlier attempt
with no timer on the node). A stand-in past the predicate's depth (256) sits in a type plain Julia cannot compile at
this depth; the depth limit is not a hole a program plain Julia runs can reach here. The budget (100,000 objects) is
reached by V2, and there the predicate answers "holds" (6 undecided answers) and the row is refused.

## Findings

| ID | finding | its case | class |
|---|---|---|---|
| 349 | At concrete types, another owner's call at a union whose one split raises a `MethodError` inside Julia's code (`push!(::Vector{Int}, ::Union{Int, String})`, `setindex!` the same) is settled and typed by Julia's result over the union, which is not `Union{}`: the raise rule reads only a call whose every run raises, so the split's no-method raise is never read. The present check accepts it too. The same pattern as the review of ne5's F2 (R7C), one level down: the rule reads the call, not each split. Proposal: at a settled call over a union, the obligation's result and the raise rule per split (the splits `settled` already looks up) | E-696, V3, V3B (`logs/rows-r1.log`, `rows-present-r1.log`) | **blocker** (a wrong acceptance); a missing rule of the engine's own, no stand-in |
| 350 | The predicate's limits reached on purpose: past the budget (V2) the answer is "holds", and the row is refused for its own reason; past the depth (V1, 300 levels) the row's process is killed out of memory, as plain Julia with no check is on the same module (E-697). No acceptance; a type past the depth is no program plain Julia compiles here. Record, with the note that the job's memory limit, not a timer, ended both | E-696, E-697: V1, V2 (`logs/rows-r1.log`, `rows-present-r1.log`, `v1-r2.log`) | to record |

Not numbered (each recorded in the review, no ID given):
- **V5, V5B:** a `FieldError` (`c.m`) and a `TypeError` (`y::Int` at a `String`) raised at every run are accepted by both
  engines. The design's fault is "no method" (rule 15 of the fully typed packages); these are no `MethodError`. The
  stage's rule choice says "a builtin's own error: not yet", which holds only where Julia's exception type is `Any`;
  where it names the error (`FieldError` for V5), the raise rule reads a raise on purpose.
- **Julia's exception type narrowed by an effects override** (`refine_exception_type`, `Compiler/src/typeinfer.jl:686`):
  a callee declared `:nothrow` (`@assume_effects`) has the exception type `Union{}`, which the raise rule reads as on
  purpose. Reasoned; only Base's code can carry it into the rule (the module's and a checked package's code is read).
