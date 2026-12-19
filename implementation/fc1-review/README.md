# The Opus review of stage fc1: its probes (E-613)

The probes of [the review of stage fc1](../../../writeup/reviews/2026-12-19-fc1.md) (design repository, branch
`fc1-review`): step (c)'s preconditions of W-192 (rule 11 and open issue 296, B5, B6, open issue 287, S2, F4 and open
issue 297). One Opus agent, no further agent. Registered as E-613 in the review's branch of the registry.

| Tree | Head |
|---|---|
| julia, the stage | `fc1` 3e65f9e96e (`wt/fc1-julia`) |
| julia, the base | `next` 69996fbfb2 (`julia-next`) |
| TraitWorld | `unified` 929d206 (the workspace's) |
| experiments | `fc1` 7cd26338 (the stage's gates n113 to n116 read from `../gates/`) |

## How to run

On a compute node, from the workspace root (QoS standby). The depot is the review's own (`wt/fc1-review-depot`), with
the stage's `wt/fc1-depot` read as a cache for the stage's build (Julia writes only to the first depot).

```
tools-local/onnode.sh -c 4 -m 32G -t 1:30:00 -- bash wt/fc1-review-exp/implementation/fc1-review/all.sh r1
tools-local/onnode.sh -c 4 -m 16G -t 0:20:00 -- bash <this>/run.sh <label> <julia tree> <this>/p7_followups.jl   # also p8, p9
python3 <this>/r1calls.py ../fc1/logs/shadow-{cprows,odecore,rows,session,tablecore}-f2.log
```

Each writes `logs/<probe>-<label>.log`. All runs one thread, one run each, on compute node csp14c01, 2026-12-19, load
13 to 17 on the node.

## The probes and what they found

| Probe | Question | Builds | Result | Log |
|---|---|---|---|---|
| `p1_cycles.jl` (a) | Rule 11 on a nested SCC: a ring `a3 → b3 → c3 → a3` and an inner ring `b3 ↔ d3`, `c3` keeping `leaf(v[1])` (rule 4's shape); fully typed callers of `a3` and `d3` | fc1, next | **fc1:** every member's `nodyncall` cleared, both callers cleared and checked. **next:** only `c3` cleared, both callers unchecked. Complete for this shape. | `p1_cycles-p1-*-r1.log` |
| `p1_cycles.jl` (b), `p7_followups.jl` (a) | A cycle across policies (fully typed `fm` with a plain `gm`) | fc1, next | No Julia cycle forms: the plain member's frame is limited, the fully typed member's row of it is `CRF_UNDECIDED` (fc1), not `CRF_CYCLE`, `cycle` 0; the module property form loses the callee (open issue 293). Rule 11 does not reach such shapes. | `p1_cycles-*`, `p7_followups-*-r2.log` |
| `p9_mixed_cycle.jl` | A cycle of one policy (a trait module, by facts) with a fully typed member `f4` (a record) and a plain member `g4` (no record), `f4`'s only call left to dispatch on a path that raises; `fs4` the same body alone | fc1, next | **fc1:** `f4`'s own rows 1 (a site, no call left to dispatch), its record's `cycle` 3, `record_answer` 3, the call of `g4` flagged `CRF_CYCLE` with 3 below; `fs4` `record_answer` 1. Both optimized codes keep calls only on the raising path. Rule 11's share took `g4`'s bits, which are the cycle's merged bits, `f4`'s own over-count among them: in such a cycle the record's answer is the bit's by construction. | `p9_mixed_cycle-*-r1.log` |
| `p8_session_undecided.jl` | A session's row written while its target had no code: is it read again? | fc1, next | **fc1:** `fm3`'s row of `gm3` flagged `0x8101` (`CRF_UNDECIDED`), `below` 0, `gm3`'s code now `nortsite` false, `nodyncall` false; `record_answer` 0; `settled_below` 3 (not settled); `fully_typed(fm3)`: `isfullytyped(session = true)` false with no session site. **next:** the same row without the flag, the same report. | `p8_session_undecided-*-r1.log` |
| `p2_split.jl`, `p7_followups.jl` (b) | Open issue 287's flags against the build's inliner, per kind of case result: `Semi` (a `SemiConcreteResult`: instance `Union{Int64, String}`, the call's type `String`), `Prop` (a `ConstPropResult`), `Conc` (a singleton: also a `ConstPropResult` here), `Wide` (no constant) | fc1, next | **fc1:** `Semi`: the build names `main@18 disjoint`, **the record flags only `main@18 asserted`**; `Prop` and `Conc`: disjoint named and flagged (with asserted); `Wide`: nothing named, asserted flagged (the safe direction). **next:** no flag. | `p2_split-p2-*-r2.log`, `p7_followups-fc1-julia-r2.log` |
| `p3_order.jl` | What gate n113's tolerance excuses | fc1 | `Dict`: 1,179 records in both orders, 31 differ, none in a marking or an answer (only the number of constant frames at an unchanged marking); the cycle: 15, 2, the same; the outer entry: 16, 3, one statement whose marking differs with frames 0 against 1, answers equal. The tolerance excuses only inference's frames on these cases. | `p3_order-r1.log` |
| `p6_gates_next.jl` | Do gates n113 and n115 discriminate against `next` (where they stop at `record_answer`)? With `record_answer` defined as the record's own answer | next | **n113 fails** (`Dict`: 11 of 1,179 records differ in their marking, `_checkaxs`'s call read at both or at its instance); **n115 passes** (rule 6 was built before the stage, as E-609 says). | `p6_gates_next-*-r1.log` |
| `p4_isft.jl`, `p7_followups.jl` (c) | The two unnamed lines of reader 1 (`isfullytyped(::MethodCheck)`) | fc1 | The method is in no fully typed mode. By facts, `c.sig !== nothing` with `c.sig::Any` is left uninferred (`!==(::Any, ::Nothing)` typed `Any`: a run-time site, both bits cleared); plain inference types it `Bool`; the record reads `!==` at two arguments as a builtin (compiler §2.7), and the optimized code by facts inlines it (`%1 === nothing`, `not_int`): no call is left. The bit over-counts; not F6's class. | `p4_isft-r1.log`, `p7_followups-fc1-julia-r2.log` |
| `p5_weakref.jl` | B6 spot check: the `WeakRef` instances whose bit is set | fc1, `JULIA_RECORD_SESSION=1` | 106 instances, 85 cleared (73 by a row of their record, 12 by their own code), as E-608; **the 21 set** keep no call and name no cleared callee among their edges. | `p5_weakref-r1.log` |
| `r1calls.py` | Reader 1's lines in I1's direction by the stage's class and by the call the optimized code keeps (`the code's call`) | the stage's logs (f2, gf2) | Comparison set: "a call left to the program's members" 1,116 + 27 lines with a kept call, every kept call a declared or an operation's function (`==` 468, `convert` 245, `IndexStyle` 207, `|` 41, `&` 38, …, the package's own operations); "a fault reached only on a path that raises" 438 with no kept call (inference's half) and 3 in sessions (no code shown); the rest 43 with no kept call. | (stdout; the review) |

## The addendum's probes (2026-12-19, julia `fc1` 9f91f7c2b1, after the stage's changes)

Logs `*-a1.log`, `*-a2.log`; compute nodes csp14c01 and csp14c02, one thread, one run each. The tree `wt/fc1-julia` is built at 9f91f7c2b1. The build of 3e65f9e96e is gone, so p11 lays that commit's `split_result_flags` over the build instead.

| Probe | Question | Builds | Result | Log |
|---|---|---|---|---|
| `p2_split.jl` again | F3's fix on p2's shapes | 9f91f7c2b1 | `Semi`: named disjoint, flagged disjoint (and asserted); `Prop`, `Conc`: named disjoint, flagged both; `Wide`: nothing named, flagged asserted | `p2_split-a1.log` |
| `p10_split_more.jl` | Is there a shape where the build names a result the record does not flag? Seven shapes: `@noinline` semi-concrete, a semi-concrete union disjoint from the declaration, a result within it, two returns, two members, `@noinline` constant propagation, a method that only throws | 9f91f7c2b1 | **0 named and not flagged.** For `SemiUnion` and `SemiMulti` the build names nothing although the member's result lies outside the declaration: see p13 | `p10_split_more-a1.log` |
| `p11_n116_old.jl` | Does gate n116 discriminate? 3e65f9e96e's `split_result_flags` laid over the build (`Core.eval`; a counter shows it ran) | 9f91f7c2b1 | **fails** at `Semi116` ("the record flags a disjoint result"; the old function ran 8 times); the gate as built passes (`n116_declared_results_named-n116-a1.log`); on `next` it stops at a missing function | `p11_n116_old-n116old-a2.log` |
| `p12_semiunion.jl` | `SemiUnion`: the check's faults and its code | 9f91f7c2b1 | 0 faults; main's code inlines the member body, `φ ("one", :one) :: Int64`, no check | `p12_semiunion-a2.log` |
| `p13_multireturn.jl` (a) | the program check's code of p2's `Wide` | 9f91f7c2b1 | `φ ("one", %28) :: Int64` returned as `Int64`, 0 faults: `ir_inline_item!` types an inlined body's return phi by the call's declared result, so `ir_inline_unionsplit!` puts neither `_declared_wider` nor `_declared_disjoint` | `p13_multireturn-a-a1.log` |
| `p14_build.jl`, `prog/multi.jl` | the same member as a trimmed binary (n99's driver) | 9f91f7c2b1, next | the verifier names only `write(::IOContext{S}, ::UInt8)` asserted; **the binary prints `write returned 1 (Int64)`** with one argument, where the session returns `"one"`; 41 with two. The same on `next` | `p14_build-a1.log`, `p14_build-next-a1.log` |
| `p15_session_split.jl` | the same member through the split table's pointer in a session's fully typed code | 9f91f7c2b1 | asserted: `TypeError` (the hole is in the inlined case) | `p15_session_split-a1.log` |
| gates n113, n115, n116; `p3_order.jl` | the stage's gates on the fix; n113's tolerance | 9f91f7c2b1 | pass; p3 as before (`Dict` 31 records, the cycle 2, the outer entry 3, frames only) | `n11*-a1.log`, `p3_order-a1.log` |
