# ne7-review: the review of move 2's seventh stage (E-709, E-710)

The review of stage ne7, the fix of the review of ne6's finding 349 ([the review](../../../writeup/reviews/2026-12-21-ne7.md),
design branch `ne7-review`). Code and probes only (the design documents are paused): no registry rows; the findings
are below.

- **julia** d6bdd51ceb (`wt/ne5r-julia`, read only), the stage's.
- **TraitWorld** `ne7` fcf25c3 (`wt/ne7r-tw`, read only; 09d616d the raise rule per split, fcf25c3 the owner and notes
  per package); the control `ne6` 6243555 (`wt/ne6r-tw`) for finding 356's probe.
- **The setting:** `common.sh` (as `../ne7/common.sh`); `SETTING=on` (the default) stacks `../ne7/prefs-on/`. Depots
  `wt/ne7r-depot` (ne7) and `wt/ne6r-depot` (ne6).

## How to run

```
tools-local/onnode.sh -c 4 -t 2:00:00 -m 32G -- bash wt/ne7r-exp/implementation/ne7-review/batch1.sh   # E-709 and 356's first probe
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne7r-exp/implementation/ne7-review/batch2.sh   # W1, W4; 356 with its worlds
tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne7r-exp/implementation/ne7-review/batch3.sh   # 356 in one world (p356c.jl)
rows.sh <label> [row prefixes…]   (ROWS=<dir>, SETTING=off: as ../ne6-review/rows.sh)
```

- `rows/`: the review's rows (`w*.jl`), each in a process of its own by `../ne6/corpus.jl`.
- `p356.jl`, `p356c.jl`: finding 356's probe (two packages, `check_bounds` by hand); `worlds.jl`: where a check
  advances the world.

## Results, 2026-12-20/21

One compute node (csp14c01), QoS standby, 4 cores a job, the node's load 58 to 68 of 128 (each log's header).

### E-709: the rows (question 1)

`logs/rows-ne6rows-r1.log` (the review of ne6's rows on ne7), `logs/rows-r1.log`, `rows-r2.log` (this review's rows),
`logs/rows-present-r1.log`, `rows-present-r2.log` (the present check), `logs/rows-corpus7-r1.log` (the stage's 16 new
corpus rows on ne7).

| row | what | bounds engine (ne7) | present check |
|---|---|---|---|
| V3, V3B (the review of ne6) | `push!`, `v[1] = y` at `y::Union{Int, String}` | **refused**: "every run of a split raises a MethodError" | accepted (T-208) |
| V2, V4, V6, V7 | as at ne6 | refused | – |
| V5, V5B | a `FieldError`, a `TypeError` at every run | accepted, as at ne6 (rule 15 names "no method") | – |
| RX3, RX3B, E7A1 to E7A9, E7P1 to E7P5 | the stage's rows | every must-refuse row refused for its own reason (11), every must-pass row passes; 0 tripwire hits | – |
| W1 | another package's declared function at `Union{Int, String}`, its method `Int(x)` | refused, but by the declaring package's own check (`Int(::Opaque)`: no method covers the bound); the call's own rule not reached | refused |
| W2 | `push!` of a tuple of three five-member unions: 125 splits | refused, "not yet: a call over more than 64 splits" | **accepted** |
| W3 | `append!(v::Vector{Int}, ["one"])` | **accepted; raises** | **accepted** |
| W3B | `Vector{Int}(::Vector{String})` | **accepted; raises** | **accepted** |
| W4 | `push!` at `y` from a four-way conditional (`Int`, `Float64`, `Char`, `String`) | refused, a split's `MethodError` | **accepted** |

### E-710: finding 356's probe (question 2)

`logs/p356-*.log`, `p356-*-worlds.log`, `p356c-*.log`, `worlds-r1.log`.

- **The probe:** P356's entry `e1` calls P's internal `p1`, which makes a call no method takes (`+(Int, String)`).
  Q356's entry calls `P356.p1(1)`. Every argument is a constant, so Julia's own inference of the call runs under the
  check's interpreter and owner. Both modules are in no fully typed mode, and `check_bounds` is called by hand.
- **Q's check, then P's:** P is refused for its own fault, with ne7 and with ne6. The two checks never shared a world.
  - Q's check after a fresh start took world 41162 and P's took 41163 (`p356-*-worlds.log`).
  - After a definition, each check advanced the world before taking its own: Q 41171, P 41173 (`p356c-*.log`).
  - Two packages did share a world (41167) only in the order P then Q, which is not 356's order.
- **Why the checks never share a world** (`worlds-r1.log`): a package's first check advances the world before taking it.
  - `package_entries` +1, `check_signature` +1, `_served_check_signature` +1.
  - A second check of the same package in the same world advances nothing.
- **Result:** 356's hole was not reproduced. The per-package owner (ne7, `owners` in `p356c-ne7r.log`) is harmless and
  the principled form.

## Findings

| ID | finding | its case | class |
|---|---|---|---|
| 362 | A `MethodError` inside Julia's code at types it knows, raised on the runs that reach it and not at a split of the module's call: `append!(v::Vector{Int}, ["one"])` (W3), `Vector{Int}(::Vector{String})` (W3B). Julia types the call `Vector{Int}`, so the raise rule never reads it: it reads a call's result and each split of the module's call, not a statement in the callee. Accepted by both engines. Per rule 15 of the fully typed packages ("a call that has no method at the types it knows, in code reached from a checked entry"), a failure; per the stage's note, the obligation's reach. Proposal: decide rule 15's reach for Julia's code at concrete types. If it holds, the obligation's raises read from Julia's inference of the callee (the closed check's verifier on the obligation, or `raise_kind`'s walk for statements typed `Union{}` with a no-method call, not only where every run raises) | E-709, W3, W3B (`logs/rows-r1.log`, `rows-present-r1.log`) | a wrong acceptance shared with the present check: blocks a claim of soundness and the switch's default, not the merge; a missing rule of the engine's own, no stand-in |
| 363 | 356's premise was not reproduced (E-710). Each package's first check, and each check after a definition, advances the world before taking it (`package_entries`, `check_signature`, `_served_check_signature`: one each), so two packages' checks did not meet in one world in the order 356 names. That a check advances the world at all means it defines something in it; what is not located (traits §14.1: "the check leaves nothing in the world") | E-710, `logs/worlds-r1.log`, `p356c-ne7r.log` | to record; the fix (the owner per package) harmless |

Not numbered (in the review):
- **The 345 argument holds.** A frame with faults is read in the pass that infers it. `READ` takes a method only where
  its frame was reached or had a fault, and `passed` is asked before `READ`.
- **354, 355:** false refusals, not before the merge. 354 has its fix at hand: the splits' results, which the split
  rule already computes.
- **The extra ~1 s** of `ODECore`'s first check is not profiled. The stage's README names its cause without a profile.
