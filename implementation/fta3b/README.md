# FT-A3 (b): S3, S4 and `fully_typed`'s root causes from the record (W-192, move 3 step (b))

Step (b) of [move 3's design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) (§3, §4, §9), with its two
preconditions from [the Opus review of (e) and (a)](../../../writeup/reviews/2026-12-19-fta3a.md): S3 ("settled below"
per strongly connected component of records) and S4 (a constant's frame without a record read by its code's bits; compiler
C-188). By one Opus agent, no further agent. The registry's E-599, E-600, E-601.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `fta3b` | `next` 61c6ba31b3 | `wt/fta3b-julia` (seeded from `julia-next` by `wt/fta3b-seed.sh`; `seedcheck.sh --fix`: 17 manifests fixed) |
| TraitWorld | `fta3b` | `unified` a1892da | `wt/fta3b-tw` |
| TraitDifferentialEquations | — (no change) | `unified` 21797a5 | `wt/fta3b-tde` (detached; its `Project.toml` names `../fta3b-tw`, not committed) |
| experiments | `fta3b` | `main` 09cd3dca | `wt/fta3b-exp` (this directory; gates `n108`, `n109`, `n110`) |
| writeup | `fta3b-writeup` | `main` 12598a1 | `wt/fta3b-writeup` |

## How to run

On a compute node, from the workspace root (`tools-local/onnode.sh`, QoS standby), as step (a)'s scripts (`../fta3a/`),
with the stage's trees:

```
tools-local/onnode.sh -c 8 -t 3:00:00 -- bash <this>/check.sh <label> corpus lib all 'wt:n10[89]_*' 'wt:n110_*'
DEPOT=wt/fta3b-depot-shadow tools-local/onnode.sh -c 4 -m 32G -t 3:00:00 -- bash <this>/shadow.sh <label> cprows session rows tablecore
DEPOT=wt/fta3b-depot-shadow-ode tools-local/onnode.sh -c 4 -m 48G -t 3:00:00 -- bash <this>/shadow.sh <label> odecore
SHADOW=1 tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/check.sh <label> 'n9_*' 'n74_*' 'n8[345]_*' 'n95_*' 'n101_*'
julia --startup-file=no <this>/s3order.jl                                        # E-599
julia --startup-file=no --project=<the library> <this>/reports.jl                # E-601
tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/m-builds.sh <label>
tools-local/onnode.sh -c 16 -t 4:00:00 -- bash <this>/suites.sh <label> [tde forks nd mbuilds]
bash <this>/summarize.sh logs/shadow-*-<label>.log
```

`wt:<pattern>` runs the stage's own gates (this worktree's `gates/`), which the workspace's `run_all.sh` does not see.
Each writes `logs/<what>-<label>.log`; a preempted job is run again with the same label.

## 1. S3: "settled below" per strongly connected component (julia `Compiler/src/callrecord.jl`)

- **The rule.** A record's answer is the greatest over its reach of each record's own part: a row not settled, or a
  target whose code's bits say a fault lies there, makes it *not settled*; a target with no code yet (a recursion
  cycle's member inference has not finished, a match inference did not reach) makes it *not known*, which is not settled;
  else *settled* (`SB_SETTLED < SB_UNKNOWN < SB_NOT`). So it is decided per strongly connected component of the records'
  targets (Tarjan's walk, iterative: `settled_below(sb, rec)`, `SBWalk`): every member of a cycle of calls gets one
  answer, whatever record the first question was about. A record whose own part is not settled ends its walk there (an
  answer that absorbs everything above it).
- **The memo is out of the record** (`CallRecord` has no `settled` field; its fields are all `const`): the answers of
  one process of questions are a `SettledBelow`, made per record written (`write_call_record!`), and a check's own
  (`ClosedCheck.below`) keeps, for the round, only the answers no target without code took part in, which no later code
  changes within the round; it is emptied at each round and at the check's end. So an image keeps only what the record
  states.
- **Where it decides:** the marking of a call into which constants propagated (read at its constant's frame, at both, or
  at its instance; compiler §2.7). Readers 1 and 4 in shadow read the rows' kinds and targets, not the answer.

## 2. S4: a constant's frame without a record, read by its code's bits (closes compiler C-188)

- In a session only frames of a method in a fully typed mode carry a record, so Base's constant frames (`ntuple(f, 3)`,
  `setproperty!` at a constant name) have none. Such a frame is now read by its code's bits (`frame_settled` already
  computed them): the row's target is `FrameBits(instance, effects)`, `below` the frame's bits, and the call is marked to
  be inlined where the frame is settled and the instance is not; read at both (the instance and the frame's bits) where
  neither is (`row_targets!`).
- Gate `n108_call_record` (4) flipped: `cp2_108`'s row is marked, its target the frame's bits, nothing left to dispatch
  below it.

## 3. Step (b): `fully_typed`'s session sites and root causes from the record (TraitWorld `src/fullytyped.jl`)

- **The query** (`_record_sites`, the design's §3, reader 12): from the record of the entry's code compiled by facts,
  else one made on demand and checked against the session's code of the same policy (B10), down each settled call whose
  `below` says a fault lies in the code it reaches, to each call left to run time on a path that returns (`CR_RTSITE`,
  `CR_DYNAMIC`): a site, keyed by its place in the code as written (instance, statement). Its kind from the row's callee
  (an unknown function value, a splat, a call in the latest world, else a dispatch); its call at the types the row keeps;
  its root cause the origin of its function value or of its first argument of an abstract type, in the code's own terms
  (`_origin_text`): an argument, a global, a joined variable with its types, a field's declared type, a container's
  element type, an operation's declared result, a call dispatched when it runs, a new value, or a call's result followed
  into the callee's record (through up to three callees). The entry's abstract result: the origin of the first value its
  code returns of an abstract type (the record's `result`). At most 400 records are read (`complete`, `unread`).
- **The report** (`fully_typed_by_type`, `_build_sites`): the build's own check gives the verdict and the faults, as
  before; each fault is reported at the session's site for the same call or the nearest call above it in the check's
  chain of callers, by the place in the code as written of each frame of each statement's inlining scope
  (`_written_frames`, `_chain_places`), not by file and line; a call with no such site as the build names it. The
  session's sites no fault names are the calls a build resolves and a session leaves to run time (T-202: the record's
  rule is the code's bits' rule, so a lookup that does not cover its call is a site).
- **Pirates** (`_pirate_sites`): the dispatch edges of the code the build's check made (compiler §3.1, read through
  `ForwardToBackedgeIterator`), at a method neither owned nor Julia's whose definer holds no stake in the call's
  signature; named at the line of the row whose targets reach it, else at the caller's method (a call folded to a
  constant reaches nothing).
- **What the record keeps for it** (julia 0b58fe1504, 33b6b999d7, 7a4553cdfb): the origin of each value the code returns
  whose type is not concrete (`CallRecord.result`), a joined variable's types and the function of the call that made a
  value (in the origin's tuple); a field read by Base's `getproperty` (`x.f`) named as a field (step (a)'s origin
  compared the compiler's own `getproperty`, which is `getfield`, so every `x.f` was a call's result); a variable's origin
  its reaching definitions over the frame's blocks (step (a) took every assignment of the variable across blocks: the
  convert of a declared result, `f(x::Int)::Int = g_z1(…)`, read its own result as a second definition); a record made on
  demand checked against the session's code at the policy it was inferred at (step (a) compared a plain method's
  on-demand record by facts with its plain code, so refused it: `deeper(::Holder)`).
- **Removed:** the session walk's sites, root causes, result cause and pirates (`_site`, `_origin`, `_return_cause`,
  `_lineof`, `_note_pirate!`, the sites and pirates of `_scan!`), the join by file and line, reader 12's shadow. What is
  left of the walk reads `verify_main`'s targets alone (`_verify_walk`, `_scan_targets!`; open issue 291, §5 below).

## 4. E-599: "settled below" and the order of the questions (`s3order.jl`)

Nine program checks (the review's case, a cycle of two records whose first has a later call left to dispatch; CP1, CP2,
CP4; Base's `sort!`, `string`, `Dict`, `join`, `sprint(show, ::Tuple)`), every record of each asked forwards and
backwards over the check's records, one memo per order. julia `fta3b` 0b58fe1504 (`logs/s3order-b1.log`) and `next`
61c6ba31b3 (`logs/s3order-base.log`, step (a)'s marking); one thread.

| Checks | Records | Rows | Step (a)'s memo: records whose answer depends on the order | The components' rule: the same | The memo settled where the rule is not | Not known (a target with no code) | Marked to be inlined | Read at both |
|---|---|---|---|---|---|---|---|---|
| the nine | 5,408 | 23,815 | **1** (the cycle: `b` settled asked after `a`, not asked first) | **0** | 18 (the cycle's `b`; 17 records of `Dict`'s check that reach a target with no code) | 17 | 105 (105 on `next`) | 48 (37 on `next`: `Dict`'s check 47 against 36) |

- In Base's code the order never changed an answer: a cycle's member decided settled before a later part of the cycle
  is found not settled is rare; the 17 records of `Dict`'s check that the memo called settled reach a target with no code
  (a match inference did not reach), which the rule reads as not known.
- Gate `n109_settled_below` holds the cycle (both members not settled in either order; the memo's answer differs), every
  record of the check forwards and backwards, the check's own memo alike, a target with no code not settled, and no memo
  field in the record.

## 5. `verify_main`: its targets still the walk's (open issue 291)

- `verify_main` shared the session walk with `fully_typed`. Its holes and pirates now are `fully_typed`'s (the build's
  check, the record's root causes, the check's edges). Its `targets` and `entrypoints` are not on the record: an
  operation's call, a `Callable`'s call and a wrapper's call are settled rows, which keep no callee and no types, so the
  record cannot name their members; and the build's own check, which holds the members by its splits, gives other
  targets and fewer entry points (`logs/vmprobe-b1.log`: `double(::Float64)` is reached by the box's call method's fact,
  `compiled_for` is compiled once at `Shape2`). Read from the check, the report would change; so the walk is kept for
  `verify_main`'s targets alone (`_verify_walk`, `_scan_targets!`: no sites, no root causes, no pirates), and the change is
  open issue 291 for the main session (mine).

## 6. The runs

| Run | Trees | What | Result | Log |
|---|---|---|---|---|
| `b1` | julia 0b58fe1504, TraitWorld 6c0c01b | gates n108, n109 (the stage's), E-599 | n108, n109 pass; n110 failed on the gate's own sum (fixed: 6.0) | `logs/quick-b1.log`, `logs/s3order-b1.log` |
| `c1` | julia 0b58fe1504, TraitWorld 6c0c01b | the corpus, the library's 26 files, every gate | the corpus 98 of 103 (X14, Y6, Z9, N13, N14 expected); 26 files pass; the gates: see below | `logs/check-c1.log` |
| `s1`, `g1` | the same | the shadow log over the comparison set | reader 4: `ODECore` as E-598 (1 in I1's direction, the asserted result); the gates' program checks **2 in I1's direction** (`convert` below `setproperty!`, gate n74): a limited frame read by its bits; fixed (33b6b999d7) | `logs/shadow-*-s1.log`, `logs/shadow-g1.log` |
