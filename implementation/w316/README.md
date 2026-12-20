# w316: a box's member and a value read from a field typed by the trait (open issue 316; E-671 to E-674)

A priority stage for [open issue 316](../../../writeup/open-issues.md#5-implementation-and-measurements), found by the
review of stage w197 (F1, F2; E-638): an operation's call at an explicit box (`Dynamic{X}(x)`), or at a value read from a
field typed by the trait, returned the result of a member whose check failed (`1.5` from `gsz`, declared `::Int`), in a
session and in a trimmed binary.

- **Where it was** (§2): three places, one per way.
  - The box's member was never noted: Core's constructor `Dynamic{X}(@nospecialize x)` has no set in its signature, so
    `jl_member_note_use` returned at its first test, and dispatch asked no hook at the box either.
  - The box made where its operation is called was a `PartialStruct` holding `FW{Int64}`; constant propagation through
    the forwarding method reached the member's own `gsz` (`Const(1.5)`), and `handle1` took that result for its effects
    and **joined** its type into the call's (`Union{Float64, Int64}`), so the code was `return 1.5`.
  - The field's and the split's member was noted and failed, and the call was left to dispatch, but the method cache's
    entry that inference's own method matching made for `Place(::FW{Int64})` was never lowered: `jl_member_note_use`
    lowered it only at a concrete type, and a constructor's call (`Type{Place}`) is a dispatch tuple, not a concrete
    type. Dispatch hit the entry and never asked the hook.
- **The fix** (julia `w316`, §3): the rules of traits §5.10 and §7.7 and compiler §7.1 and §10.4, applied.
  - Making a box of a member is a use of its membership: inference notes the member where the box's constructor is
    resolved at a member's type, and dispatch and `invoke` ask the hook at the box's constructor.
  - A const result outside the call's type is not taken: the call's code asserts the declared result.
  - A failed answer lowers the cache entry of the call it leaves at a dispatch tuple.
- **Status:** built and checked; stopped before the merge, for the review. Gates n130 to n132 fail on `next` and pass on
  the fix (§4). TraitWorld is unchanged (`w316` = `unified` 47e4f2b).

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- …`):

    bash experiments/implementation/w316/ways.sh <label> <julia tree> <library tree> [way ...]     # E-671, logs/ways-<label>.log
    bash experiments/implementation/w316/builds.sh <label> <julia tree> <library tree> [prog ...]  # E-672, logs/builds-<label>.log
    bash experiments/implementation/w316/boxcost.sh <label> <julia tree> <library tree>             # E-673, logs/boxcost-<label>.log
    bash experiments/implementation/w316/gates.sh <label> <julia tree> <library tree>               # n130 to n132 from this tree
    bash experiments/implementation/w316/dbg/run.sh <label> <julia tree> <library tree>             # the cache probe, logs/dbg-field3-<label>.log
    experiments/tools/oracles/oracles.sh <julia tree> <label> [--quick]                             # E-674 (OUT=…/w316/oracles-*)

- `prog/ways.jl <way>`: each way in a process of its own; `W316_TYPED=1` prints the optimized code. `prog/box.jl` is
  `../w197-review/prog/box.jl` with the build process's report of the library's origin (as `../w197/prog/faultmember.jl`
  has it); `prog/goodbox.jl` is its control, boxes at members whose checks pass; `prog/qnew.jl` the way of open issue 331.
  `builds.sh` is `../w197-review/ways.sh` with its programs from `prog/` or `../w197-review/prog/`.
- The builds named: `next` d5d6167518 (`julia-next`) with TraitWorld `unified` 47e4f2b; julia `w316` a55497b908 (the fix)
  and 0d77133d45 (the same with two values promised rooted for the static check of GC roots: no change to what runs),
  with TraitWorld `w316` 47e4f2b. Each log's header names its build.

## 1. The probe table (E-671, E-672)

`FW{P}` is a member of `Grow` by its pattern; its `gsz` returns `1.5` where `gsz(x::Grow)::Int` is declared, so its
check fails. `GW{P}`'s returns `2` and holds. In a session each way runs in a fresh process (`logs/ways-next.log`,
`logs/ways-fix.log`; grep `ways: <way>:`); "again" is the second call in the same process. The builds are trimmed
(`logs/builds-next.log` and `logs/builds-next-qnew.log`; the fix: every program on a55497b908 in
`logs/a55497b908/builds-fix.log`, `box`, `goodbox` and `qnew` again on 0d77133d45 in `logs/builds-fix.log`; grep
`<prog>: build`).

| The way | The rule | `next`: session; build | The fix: session; build |
|---|---|---|---|
| an explicit box, made where its operation is called (`boxed`; `box.jl`) | the member's `ImplementError` (traits §5.10, §7.7); a build refuses it, named (compiler §7.6) | `1.5`, typed `Union{Float64, Int64}`, code `return 1.5`, the member never noted; build exit 0, binary `1.5` | `ImplementError`, at the first call and again; build exit 1: `unresolved call: the member FW{Int64} of Grow failed its check … from statement Dynamic{Grow}((…)::FW{Int64})` |
| a value stored in a field typed by the trait and read back (`field`) | `ImplementError` | `1.5`, the answer at `FW{Int64}` failed | `ImplementError` |
| the box made in a function of its own and called in another (`passed`) | `ImplementError` | the assertion's `TypeError` | `ImplementError` |
| a split over two members through a field (`splitw`, at FW; `split.jl`) | `ImplementError` | `1.5`; build refused and named at `Place(::FW{Int64})` | `ImplementError`; build refused and named, as on `next` |
| the box at a member whose check passes (`goodbox`; `goodbox.jl`) | `2` | `2`, code `return 2`, the member never checked; build exit 0, binary `2` and `3` | `2`, code `return 2`, the member checked and passed; build exit 0, binary `2` and `3` |

Beside them, the ways the stage's rules do not reach and the ways the other stages built:

| The way | The rule | `next` | The fix |
|---|---|---|---|
| the box made at a type the code does not know (`atop`) | `ImplementError` | `TypeError` | `ImplementError` (dispatch at the box's constructor) |
| a box made by `new` alone, Core's `_new_dynamic` (`rawbox`) | the declared result asserted (compiler §7.1) | `1.5`, typed `Union{Float64, Int64}` | the assertion's `TypeError`, typed `Int64` |
| a field set by `new` in an inner constructor that takes any value (`qnew`; `qnew.jl`) | `ImplementError` | `1.5`, typed `Float64`; build exit 0, binary `1.5` | **`1.5`**, as on `next` ([open issue 331](../../../writeup/open-issues.md#5-implementation-and-measurements)) |
| a store into a mutable field typed by the trait (`mfield`) | `ImplementError` | `TypeError` | `TypeError` (open issue 331) |
| a store into a `Vector{Grow}` (`elem`) | `ImplementError` | `TypeError` | `TypeError` (open issue 331) |
| `direct.jl`, `splitmethod.jl`, `forwarder.jl`, `unused.jl` (w197's ways) | a build refuses, named | refused and named | refused and named, as on `next` |
| `callable.jl` (a `Callable` returning outside its signature) | the box's `TypeError` | binary `TypeError` | binary `TypeError`, as on `next` |
| `splitgood.jl` (members that hold, stored through a constructor) | `2`, `3` | binary `MethodError` (compiler C-86) | binary `MethodError` (C-86), as on `next` |

## 2. Where it was

- **The box's member was never noted.** Inference resolves `Dynamic{Grow}(::FW{Int64})` to Core's constructor
  `Dynamic{X}(@nospecialize x) where X` (`base/boot.jl`), whose signature names no set. `jl_member_note_use`
  (`src/gf.c`) notes a member only at a position the method's signature types by a set, and returned at its first test
  (`!jl_has_open_set_in(m->sig)`). Dispatch at the box's constructor asked no hook for the same reason
  (`member_hook_at_method` reads the method's signature). So no way through a box checked its member, in a session or
  in a build's queue.
- **The box's call took the member's result, joined.** The box made where its operation is called is a `PartialStruct`
  `Dynamic{Grow}` holding `FW{Int64}`. `gsz(box)` resolves to the forwarding method `gsz(x::Dynamic{<:Grow})`, inferred at
  `Dynamic{Grow}` as the declared `Int` (its inner call is at a value typed by the set: split and asserted). Constant
  propagation with the `PartialStruct` reads the object as `FW{Int64}` and reaches the member's own `gsz`: `Const(1.5)`,
  with better effects. `handle1` (`Compiler/src/abstractinterpretation.jl`) took it for its effects and joined its type
  into the call's (compiler §7.1, "A const result taken for its effects joins its type"): `Union{Float64, Int64}`, and the
  inlined code is `return 1.5`, with no assertion.
- **The field's and the split's call never reached the hook.** `Place(g::Grow)` is a method at the set, so the member is
  noted, the queue's check fails and the call is left to dispatch: `dynamic Main.Place(%1)`. But inference's own method
  matching (`jl_matching_methods` → `ml_matches` with `cache_result`) caches a method-cache entry for a dispatch tuple
  with one match, `Tuple{Type{Place}, FW{Int64}}`, and `jl_member_note_use` lowers that entry only where the call's types
  are a concrete type (`jl_is_concrete_type(spec)`): a constructor's call has a `Type{Place}` argument, a dispatch tuple
  that is not concrete. Dispatch hit the entry, never missed, and never asked the hook. `logs/dbg-field3-next.log`: after
  the failure, the entry `Tuple{Type{Place}, FW{Int64}} [41089:∞]` (grep `after return_types`); `member checks: … at
  dispatch 0`. The getfield then returns `FW{Int64}`, and `gsz` at it (a dynamic call at `Any`) runs the member's method.

## 3. The fix

julia `w316` a55497b908, 0d77133d45 (off `next` d5d6167518):
- **`src/gf.c`:**
  - `box_constructor_set`, `box_sets`, `box_member_arg`: the set (or an intersection's sets) of a call
    `Tuple{Type{Dynamic{S}}, T}`, and whether `T` is a member to note (concrete, through a membership, no kept form, `T <: S`).
  - `jl_member_note_use`: the per-pair work moved into `member_note_pair`, called for each position the method types by a
    set (as before) and for each set of the box's constructor. The cache entry of a call whose member failed or stands past
    the bound is lowered where the call's types are a dispatch tuple (was: a concrete type). It lowers the entries at the call's own types only: a vararg's or a `@nospecialize` argument's wider entry still serves the call (open issue 337).
  - `member_hook_at_method` (dispatch's and `invoke`'s miss): the per-pair check moved into `member_hook_at_pair`, called for
    each position as before and for each set of the box's constructor; `invoke`'s miss asks it at the box's constructor too.
- **`Compiler/src/abstractinterpretation.jl`:** a const result whose type is not within the call's is not taken, for its
  effects or its exception type either, at a call (`handle1`), at `invoke` and at an opaque closure's call. The join is gone.

What follows from the rules, by way:
- A box at a known member type: noted; the queue checks the member before the code runs. Where the check fails, the code
  is ended and inferred again; the constructor's call is left to dispatch, which asks the hook and raises the member's
  `ImplementError` where the box is made. A closed build cannot leave the call: its verifier refuses it and names the
  member (`verify_failed_member_note`, W-197's).
- A box at a type the code does not know: a dynamic call of the constructor; dispatch asks the hook at its miss.
- A box at a member whose check passes: the member is checked once, and the code is as before (`return 2`; §5).

## 4. The gates

| Gate | What it pins | `next` d5d6167518 | The fix |
|---|---|---|---|
| `n130_box_member_session` | the five session ways raise the member's `ImplementError` at the first call and again; the control `goodbox` returns `2` with the code `return 2` | FAIL: `boxed`, `field`, `splitw` return `1.5`; `passed`, `atop` raise `TypeError` (`logs/gates-next.log`) | PASS (`logs/gates-fix.log`, on 0d77133d45; `logs/a55497b908/gates-fix.log` on a55497b908) |
| `n131_box_member_build` | `box.jl` refused with the member named, the library loaded from its image; the control `goodbox.jl` builds and prints `2` and `3` | FAIL: built, 0 errors, binary `1.5` | PASS: refused, `Error #1: unresolved call: the member FW{Int64} of Grow failed its check`; the control `2`, `3` |
| `n132_const_result_asserted` | a box made by `new` alone at `FW{Int64}`: the call typed within `Int`, and it raises; the control at `GW{Int64}` returns `2`, code `return 2` | FAIL: typed `Union{Float64, Int64}`, returns `1.5` | PASS: typed `Int64`, `TypeError` |

The session ways, the gates and the builds ran on a55497b908 first (`logs/a55497b908/`) and again on 0d77133d45, with
the same results. `logs/gates-next-first.log` is the first run on `next`, before the programs reported the build process's library origin
(n131 then failed on that line too).

## 5. What a box at a passing member costs (E-673)

`prog/boxcost.jl` over a vector of 10^7 integers, `GW{P}`'s `gsz` `2 + (x & 1)`; three runs each in a fresh process, one
node, `next` then the fix one after another (`logs/boxcost-next.log`, `logs/boxcost-fix.log`; grep `boxcost: box `,
`boxpass`, `plain`; load 19 to 23 on a 128-core node). Idiomatic trait code, against the member's own call (plain code on the build).

| Case | `next` d5d6167518 | The fix 0d77133d45 |
|---|---|---|
| the box made where its operation is called (`box`) | 0 bytes; 1.634–1.648 ms; 2 calls, 0 `new` in the loop's code | 0 bytes; 1.635–1.646 ms; the same code |
| the member's own call, the baseline (`plain`) | 0 bytes; 1.644–1.657 ms | 0 bytes; 1.647–1.652 ms |
| the box passed on to a function of its own (`boxpass`) | 160,000,000 bytes; 167.6–179.2 ms | 160,000,000 bytes; 61.1–64.0 ms (the program's order: see below) |

- **The box at a passing member costs what it cost,** and what the member's own call costs: the same code, no allocation
  (the box is decided where the code is compiled, compiler §4.8). The check runs once, at the first compile.
- **The box passed on runs at the speed of the candidates its receiver was compiled with; it follows the program's order,
  not the build** (the review's E-682, `../w316-review/`: `logs/boxpass-*.log`). `through(d::Dynamic{Grow}) =
  gsz(d)` calls the forwarding method, whose call at the object is the split over `Grow`'s candidates. A pattern's
  member joins the candidates once checked, and a function's candidates are fixed when it is compiled (compiler §7.2).
  In `prog/boxcost.jl` the function that makes the box, `boxsum`, is compiled first, and on the fix its note checks the
  member, so the receiver is compiled with the candidate (`logs/dbg-through.log`: `candidates of Grow: Any[]` against
  `Any[GW{Int64}]`). With the receiver compiled first the fix takes 167.9–178.0 ms and `next` 173.4–177.8 ms; with the
  member checked first, through a method at the set, the fix 60.9–62.1 ms and `next` 58.4–60.2 ms. The table's 61–64 ms
  against 168–179 ms is this program's order, not a gain of the fix.
- `logs/boxcost-next-folded.log`, `boxcost-fix-folded.log`: an earlier form of the program whose loop LLVM folded (0.0 ms);
  not used.

## 6. The checks (E-674)

The oracle matrix on the final head, one job on a compute node, 16 cores, QoS standby (`oracles-full/summary.md`, 837 s;
`oracles-quick/` on a55497b908, `oracles-sagc3/` the static check after the promises). Against E-670's run on `next`
d5d6167518 (`../w195b/runs/full-next/`):

| Oracle | `next` (E-670) | The fix 0d77133d45 |
|---|---|---|
| corpus | KNOWN, 98 of 103 | KNOWN, 98 of 103, the same 5 expected failures |
| gates | KNOWN(289), 165 of 166 | KNOWN(289), 173 of 174: `n75` as open issue 289 records; n130 to n132 among the passes |
| lib | KNOWN(309) | KNOWN(309), 25 of 26 |
| suites | KNOWN(E-373) | KNOWN(E-373): the ODE port's suite passes, the forks' session check passes, NetworkDynamics' subset with its two known failures |
| mbuilds | PASS | PASS: the four build with 0 errors, each output equal to its session's, the PNGs equal |
| base | KNOWN(304) | KNOWN(304), every count as `next`'s (`oracles-full/base.txt`) |
| scan | KNOWN(301, E-615) | the same |
| record | KNOWN(299, 308), 703 lines | KNOWN(299, 308), 703 lines |
| sagc | PASS (skipped: no `src/*.c` differed) | PASS: `gf.c`, 0 findings (2 on a55497b908: the box's set unrooted for the checker, `oracles-quick/sagc.findings`) |

- **The four binaries' sizes** (`oracles-full/mbuilds.txt` against `../w195b/runs/full-next/mbuilds.txt`): table
  4,929,528 bytes (+992), report 7,539,368 (−13,656), plot 7,153,744 (−14,768), ode 6,852,432 (−3,200). Outputs equal.
  Located by the review (E-682, `../w316-review/logs/sizes-*.log`): all of it is in the image's data (`.ldata`, symbol `jl_system_image_data`: report −14,072, plot −14,960 bytes), `.text` differs by 64 bytes and the symbols are the same; two runs of the fix give report −13,640 and −13,768, plot −14,552 and −14,576. The report and plot programs' own checks do not differ (0 notes on both builds), so the bytes are the const-result change's, in the data of Base's code in the output: reasoned, not split further.
- No new `FAIL`: no finding from the matrix.

## 7. What is left

- **Also fixed, not claimed before:** a redefinition that breaks a box's passing member is refused. On `next` the member
  was never checked, so no check instance guarded it: redefining its operation to return `2.5`, or changing a method below
  it, was accepted and the box returned `2.5`. On the fix both are refused (`ImplementError: a method is refused`) and the
  box keeps returning `2` (review E-680, `../w316-review/logs/variants-*.log`: `world_redef`, `world_below`).
- **A limit of the box's note:** `box_sets` notes at most 8 components of an intersection, silently. A box of an
  intersection of nine traits leaves the ninth's member unchecked at the box; its call is still asserted.
- **Found by the review, older than the stage** (open issues 336, 337, 338; compiler C-196): a member at a `Union`, a
  `Tuple` or a type parameter of a signature is never noted (336); a vararg's wider cache entry serves a failed member
  (337); a failed check stays failed after its method is fixed (338); a box made where inference resolves Core's
  constructor at an abstract type that is no set asks no hook (C-196).

- **Open issue 331** (a finding, in the triaged class): a member stored at a place typed by the trait where no call needs
  its membership is not checked there. A field set by `new` in an inner constructor that takes any value (`qnew`) returns
  the failed member's `1.5`, typed `Float64`, in a session and a binary, on `next` and on the fix: inference knows the
  member's type through the field's `PartialStruct` and calls the member's own method, with no declared result in play. A
  store into a mutable field or an element (`mfield`, `elem`) raises the assertion's `TypeError`, not the member's
  `ImplementError`. Its proposal needs a rule this stage's issue does not state: a store at a place typed by the set as a
  use of the membership (the `new`'s field test through an entry, a `setfield!`, a `memoryrefset!`), and where the member
  failed, the field's read not refined to the member's type. Not built (the brief's stop rule).

## 8. Dated results

| Date | Build | Result |
|---|---|---|
| 2026-12-20 | `next` d5d6167518; julia `w316` a55497b908, 0d77133d45; TraitWorld 47e4f2b | the five ways raise the member's `ImplementError` (were `1.5` or `TypeError`); `box.jl` refused, named; the control `2`, code `return 2`; the box at a passing member 1.64 ms as the member's own call, a box passed on 61–64 ms or 168–179 ms by the order of the program's compiles, on both builds (E-682); the oracle matrix as `next`'s; `qnew` `1.5` on both (open issue 331) |
