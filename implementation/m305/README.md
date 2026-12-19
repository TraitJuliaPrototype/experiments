# W-196 (m305): the member queue that ends at a growing member (open issue 305; compiler §10.4; E-626 to E-628)

A small stage for [open issue 305](../../../writeup/open-issues.md#5-implementation-and-measurements), found by W-194's
step on the pattern ([its README](../w194/README.md) §5): the member queue never ends at a member whose operation's code
reaches a member one level deeper, in a session's code that runs.

- **The defect:** the member queue of [compiler §10.4](../../../writeup/reference/compiler.md#104-the-member-hook) is a
  worklist whose items each start an inference of their own. Its only bound was one answer per (member type, set).
- **The fix** (julia `m305`): the queue is bounded as inference bounds a recursion, as W-194 bounded the build's queue.
  A member past the bound is checked at its first use by dispatch.
- **Status:** built and checked; stopped before the merge, for the Opus review. `use(GW(1))` returns 2, `p_rounds.jl`
  ends; the probe table 9 of 9 cases; gate n122 fails on `next` 6e824067fa and b56b254372 and passes on the fix; the
  corpus, the gates, the library, the ODE port's suite, the forks' session check and the four trimmed builds as before;
  the member checks in the ODE port's suite and the library's files equal before and after. Found beside it: open issue
  307 (a failed member's use typed `Any`).

## How to run

All on compute nodes (`tools-local/onnode.sh`), from the workspace root:

    bash experiments/implementation/m305/probes.sh <label> <julia tree> [cases…]   # E-626: the probe table, with its oracle
    bash experiments/implementation/m305/rounds.sh <label> <julia tree>            # E-627: p_rounds.jl, traced
    bash experiments/implementation/m305/check.sh <label> corpus lib all 'wt:n122_*'   # E-628 (JT, DEPOT)
    bash experiments/implementation/m305/suites.sh <label> [tde forks nd]          # E-628 (JT)
    bash experiments/implementation/m305/mbuilds.sh <label>                        # E-628: the four trimmed builds (JT)
    bash experiments/implementation/m305/sym.sh; bash …/sym2.sh                     # the ODE binary on the fix and on next: sizes

- The julia tree defaults to `wt/m305-julia`; depots `wt/m305-depot*`. `../w194/guard.jl` runs every case that can loop
  under a memory and a time limit.
- `JULIA_MEMBER_CHECKS_REPORT=1` (julia `m305`): at each process's exit, on stderr, `member checks: by the queue Q, at
  dispatch D; passed P, failed F; uses left past the bound L`. `counts.sh <log>` sums the lines of a log. With `=2` the
  runtime also prints each decision on a member noted with no answer:
  `member note: <member> at <set> | by <noter> at <set> | compared with <member> | queued` (or `left`; `by -` where code
  inferred inside no check noted it).
- `cases/`: the probe cases, one file each, on the trait of `cases/common.jl`. `run_case.jl <case>` runs one and lists
  the members that hold an answer; `oracle.jl <case> <log>` derives each traced decision again from the rule's text
  and checks the case's expectations (`EXPECT` in its file).

## 1. The queue and its bound

**The queue** ([compiler §10.4](../../../writeup/reference/compiler.md#104-the-member-hook); read at julia `w194`
b56b254372):
- *Filled* by inference: at a call it resolves to a method at a set (`gtwice(x::Grow)`) at a concrete argument that is a
  member, `jl_member_note_use` (`src/gf.c`, called from the compiler's `member_check_failed` in
  `Compiler/src/abstractinterpretation.jl` and from `abstract_invoke`) pushes (member type, set, the code that rests on
  it) onto `jl_member_pending`, where no answer is kept.
- *Drained* by `jl_member_queue_drain` (`src/gf.c`): where an outermost inference returns (`jl_type_infer_policy`), after
  a check at dispatch (`member_hook_at_method`), and in each round of a closed build (`closed_check`,
  `Compiler/src/typeinfer.jl`). It asks the library's hook for each pair and keeps the answer; its tail drains again
  what the checks it ran noted.
- *The hook* (TraitWorld `_member_hook` → `check_first_use` → `_check_pattern_member` → `check_member`, `src/check.jl`)
  checks the contract at the member: `_check_contract!` infers each operation at the member (`_check_instance`, or
  `Base.infer_return_type`). That is an inference of its own, and its code notes the members it reaches.

**What makes `GW(1)`'s check name a deeper member.** The member's operation `gsz(w::GW) = DEEPER[] ? gtwice(GW(w)) : 1`:
the check of `GW^k` infers `gsz` at `GW^k`, whose code calls `gtwice`, a method at the set, at `GW^(k+1)`. Inference
notes (`GW^(k+1)`, `Grow`), and the drain checks it in turn. Each check is an outermost inference, so inference's limit on
a recursion (a limit on one inference's stack) does not join them.

**The bound was one answer per (member type, set),** which ends only where the members a program reaches are finite.
The rule that decides which members are checked, and when, is [traits §5.10](../../../writeup/reference/traits.md#510-checks):
a member of a family is checked at its **first use**, "the first time a call needs its membership when the program
runs". The compile queue checks a member *ahead* of its first use only because code compiled with the call resolved
reaches the member's method without dispatch; compiler §10.4's queue asked the hook for every member noted, with no
bound.

**Before the fix** (julia `m305` 7606fcdcf4, W-194's queue with the report; and `next` 6e824067fa):
- `p_rounds.jl` is the member queue: the hook is asked for `GW^1`, `GW^2`, … `GW^1500` in 120 s, one level deeper at each
  check (`logs/rounds-before.log`: `check 1500: GW^1500`); `p_rounds.jl` itself not ended in 120 s (`p_rounds: time`).
- The probes on `next` (`logs/probes-next.log`): `direct` and `mutual` end in a stack overflow after 47 s and 41 s
  (`direct: failed`, `mutual: failed`; `logs/probe-next-direct.log`: `StackOverflowError` in the library's `_judge_ended!`,
  printing a member type nested thousands of levels deep: `repeated 10661 times`); `invoke`, `used`, `fault`, `fault2` not ended in 60 s; `flip`,
  `nest3`, `mutualflip` (no growth) end and agree.

## 2. The fix

julia `m305` (off `w194` b56b254372): 7606fcdcf4 the report alone; 46468e4086 the bound; fe608c8e02, after the review
(F5), the noter and the member compared with rooted in `jl_member_note_use`'s GC frame across the lock's release (§9).
- **The chain** (`src/gf.c`): the check a task is in is kept with the task (`jl_member_check_tasks`: the task, the
  member type, the set; one entry per nesting, as before). `jl_member_chain` keeps, per (member type, set) the queue
  queues, the member whose check noted it first, or `nothing` where code inferred inside no check noted it: a path of
  the queue's tree, as inference's stack is a path of its calls. Each pair gets its entry once, where it is first queued.
- **The family** of a member is its type's name at its set: a family's members are its instances, as a method's are.
- **The predicate** (`member_note_comparison`, asked in `jl_member_note_use` for a member with no answer, not queued yet,
  noted while the task is in the check of (`M`, `Y`)): walk the chain from (`M`, `Y`) up to the first member of the noted
  member's family at its set whose own noter is of `M`'s family at `Y` (the edge from the noter's family to the noted's
  repeats there, as `edge_matches_sv` asks of inference's stack);
  - none: queued;
  - else compared with `M` where `M` is of the noted's family at its set (a direct recursion), else with that member;
    queued unless more complex by the compiler's measure (`member_more_complex`: `type_more_complex` with the two members
    as sources and inference's tuple depth, the comparison `abstract_call_method` makes), which the runtime calls.
- **Past the bound** `jl_member_note_use` answers 2 and queues nothing. The compiler (`abstract_call_gf_by_type`,
  `abstract_invoke`) infers the call without constant propagation and wraps its info in `MemberLeftInfo`
  (`Compiler/src/stmtinfo.jl`): the wrapped call's edges, no inlining or invoke (`assemble_inline_todo!` skips it), its
  type as inferred, its effects not consistent and not `nothrow`, a dynamic call (`member_left_effects`); the record of
  §3.4 reads it as a call left to dispatch (`info_kind`). The method cache's entry at the call's signature is dropped, as
  for a failure, so that dispatch misses and asks the hook.
- **Unchanged:** a member noted outside every check is queued; a failed answer leaves the call to dispatch typed `Any`;
  a member a call reaches while the task holds a runtime lock (a generated function's expansion, a constant's
  evaluation) runs and is queued whatever the bound, noted by the check the task is in; the drain itself.
- **The report** `JULIA_MEMBER_CHECKS_REPORT` (How to run).

## 3. What happens to a member past the bound

**It is checked at its first use by dispatch.** Of the three answers a design could give:
- *a fault* would refuse a program whose deeper member no run reaches: open issue 305's member is made in a branch never
  taken;
- *a run-time check* in code the inliner keeps static would be a mechanism the design does not have;
- *a check at first use* is the rule already: traits §5.10 checks a family's member "the first time a call needs its
  membership when the program runs", and compiler §10.4's dispatch asks the hook at a member with no answer, before the
  instance lookup. The queue checks ahead only because code compiled with the call resolved reaches the member's method
  without dispatch. A call past the bound is not resolved, so dispatch is where its member is first used.

**So the guarantee holds for every member a run reaches:** its check runs before its operation runs, ahead (within the
bound) or at dispatch (past it), and a failure raises the member's `ImplementError` at its use. A member no run reaches
is not checked; none of its faults can be observed.

**The call is typed as inferred, not `Any`.** The check of the member that noted it reads its operation's result (traits
§5.10, "Results"); a call typed `Any` there would fail that member's check, and the check of each member above it in
turn, though each holds. Typed as inferred, the call either returns what the method at the member returns or raises the
member's failure. Its effects say it may raise and is not consistent, so no compile-time evaluation and no dead-code
elimination removes the dispatch that checks.

**Code with such a call holds a dynamic call**, as code with a call inference limits does: such code is not fully typed
(compiler §2.7), as open issue 303 records for a recursion inference limits in a build.

## 4. The predicate's probe table (E-626)

Each condition of the rule probed where it holds and where it fails; each case in a process of its own under 3 GB and
120 s, with the runtime's trace. The oracle (`oracle.jl`) derives each traced decision again from the rule's text (the
chain of the members queued so far, the walk, `type_more_complex` with the two members as sources) and checks each
case's end: its value or error, the members that hold an answer and those that do not, that every member queued holds
one, and that no member fails its check but the one with a fault. **On the fix: 9 of 9 cases agree, every one of 67
traced decisions as the rule derives it** (`logs/probes-fix.log`: `probes: 9 of 9 cases agree`; decisions per case in
its `oracle` line). **On fe608c8e02, with the review's `inl_fault2` and `inl_ok2`: 11 of 11, 75 decisions**
(`logs/probes-fix2.log`: `probes: 11 of 11 cases agree`). Logs: `logs/probe-fix-<case>.log`, the trace's lines `member note:` (types shown with `Main.`).

**The conditions** ([compiler §10.4](../../../writeup/reference/compiler.md#104-the-member-hook)), for a member with no
answer and not queued yet:
- M1: noted by code inferred inside no check: queued.
- M2: noted inside a check, the edge from the noter's family to its own not on the chain: queued.
- M3: the edge repeats in a direct recursion (the noter of its family at its set): queued where it is no more complex
  than the noter, else left to dispatch.
- M4: the edge repeats through another family: queued where it is no more complex than the earlier member of its family
  where the edge stood, else left.
- G: a member left that a run reaches is checked before its operation runs, and its fault raised at its use: ahead by
  the queue, where the run's own compile notes it again at a root; or at its first use by dispatch, where the run
  reaches the call left.
- T: the call left is typed as inferred, so the check of the member that noted it holds.

| Condition | Where it holds | Where it fails |
|---|---|---|
| M1 | every case's root: `direct`'s `GW{Int64} at Grow \| by - \| compared with - \| queued` (`logs/probe-fix-direct.log`) | — (inside a check: M2 to M4) |
| M2 | `nest3`, three families each reaching the next, more complex each: `Scaled{Circle{Int64}}` by `Circle{Int64}` and `Rotated{…}` by `Scaled{…}`, `compared with -`, queued; 3 of 3 checked (`logs/probe-fix-nest3.log`). `direct`'s first step, `GW{GW{Int64}}` by `GW{Int64}`, whose noter is a root | the edge repeats: M3, M4 |
| M3 | `flip`, one family whose members are no more complex than their noters: `Flip{Int8}` by `Flip{Float64}`, `compared with Flip{Float64} \| queued`, and `Flip{Int16}`; 4 of 4 checked (`logs/probe-fix-flip.log`) | `direct`: `GW{GW{GW{Int64}}}` by `GW{GW{Int64}}`, `compared with GW{GW{Int64}} \| left`; the root call returns 2 in 0.06 s, `GW^1` and `GW^2` checked, `GW^3` not (`logs/probe-fix-direct.log`). The same through `invoke` (`invoke`). On `next`: `direct` ends in a stack overflow after 47 s, `invoke` not in 60 s (`logs/probes-next.log`: `direct: failed`, `invoke: time`) |
| M4 | `mutualflip`, two families in turn, no growth: `Qm{Float64}` by `Pm{Float64}`, `compared with Qm{Int64} \| queued`; `Pm{Int8}` by `Qm{Float64}`, `compared with Pm{Float64} \| queued`; 5 of 5 checked (`logs/probe-fix-mutualflip.log`) | `mutual`, two families each a level deeper: `HW{GW{HW{GW{Int64}}}}` by `GW{HW{GW{Int64}}}`, `compared with HW{GW{Int64}} \| left`; 3 checked, the fourth not (`logs/probe-fix-mutual.log`). On `next`: a stack overflow after 41 s (`mutual: failed`) |
| G, noted again at a root | `used`: a run of 8 levels returns 8; the members it reaches are noted again at a root by the run's own compile (seven `\| by - \|` lines) and checked by the queue: 13 checks by the queue, 0 at dispatch, 9 uses left on the way (`logs/probe-fix-used.log`: `by the queue 13, at dispatch 0`). `fault`: `GW^6`, left in `GW^5`'s check, then noted at a root by the run's compile, fails its check by the queue; the run that reaches it raises `ImplementError: GW{GW{GW{GW{GW{GW{Int64}}}}}} cannot be a member of Grow` (`logs/probe-fix-fault.log`: `raised:`; its one check at dispatch is the failure asked again). `fault2`: `GW^2`, checked ahead, fails, and the run that reaches it raises | — (no member a run reaches went unchecked: the oracle's "no answer for" test, every case) |
| G, at dispatch | `inl_fault2` (the review's case, F2): `gnext` declared inline, so a caller compiled after the checks inlines the code `GW^2`'s check inferred, with the call at `GW^3` left; nothing infers it again at a root. The run reaches `GW^3` through the call left; dispatch checks it first there and raises its `ImplementError` (`logs/probe-fix2-inl_fault2.log`: `at dispatch 1`, `raised:`). `inl_ok2`, the same with no fault: `GW^3` checked at dispatch, passes, the run returns 2 | — |
| T | `direct`: `GW{GW{Int64}}`'s check passes with `GW^3`'s call left (`answer: GW{GW{Int64}} passed`); in every case every member without a fault passes (the oracle) | — |

- **Controls on `next`** (`logs/probes-next.log`): `flip`, `nest3`, `mutualflip` end and hold the same answers; `used`,
  `fault`, `fault2` not ended in 60 s.
- **The counts at exit** (the report): `direct` 2 checks by the queue, 1 use left; `used` 13 and 9; `fault` 9 by the
  queue, 1 at dispatch (the failure asked again where the run reaches it), 6 left.
- **A finding beside the bound, not of it:** in `fault` and `fault2` the library warns that the member above the faulty
  one now infers its operation's result as `Any`: a failed member's use is typed `Any`, so the check instance of the
  member that calls it, judged again when the failure ends its code, infers a result outside the declared one
  (`logs/probe-fix-fault2.log`: `changed the member GW{Int64}'s call of Grow's gnext(x::Grow)::Int: it infers its result
  as Any`). Where that member's check runs after the failure, it fails though it holds. Not seen on `next`, where these
  cases never end. [Open issue 307](../../../writeup/open-issues.md#5-implementation-and-measurements).

## 5. `p_rounds.jl` (E-627)

**It is the member queue.** On julia `m305` 7606fcdcf4 (W-194's queue, before the bound) the library's hook is asked for
`GW^1`, `GW^2`, … one level deeper at each check, `GW^1500` after 120 s, inside the closed build's check
(`logs/rounds-before.log`: `check 1500: GW^1500`); neither script ends in 120 s (`p_rounds: time`,
`p_rounds_trace: time`). The rounds' drain (`closed_check`, after each round's `compile!`) runs the checks; each check's
inference notes `Place`'s constructor at the member one level deeper, a method at the set.

**The fix ends it:** `p_rounds.jl` ends in 0.7 s, the build's check of `main` in 0.22 s with 466 codes; the hook asked for
`GW^1` to `GW^5`, 2 uses left (`GW^6`, `GW^7`, compared with `GW^5`) (`logs/rounds-fix.log`: `p_rounds: ok`,
`closed_check(main): 0.22 s`; `logs/rounds-fix-p_rounds.log`: `| left`). The closed build's rounds themselves stay bounded
by their count (16, then the set saturated), as W-194 read them.

## 6. The gate

`../gates/n122_member_queue_ends.jl` (TraitWorld's project): each case in a process of its own under 3 GB and 120 s
(`p_rounds.jl` 300 s): open issue 305's `p_member.jl` returns `use(GW(1)) = 2`; `direct` and `mutual` return 2 with the
members within the bound answered and the one past it not; `used` returns 8 with each of the 9 members it reaches
answered; `fault` returns 4 for a run of 4 levels and raises `GW^6`'s `ImplementError` for a run that reaches it;
`inl_fault2` (the review's, F2) returns 2 at the root and raises `GW^3`'s `ImplementError` where the run reaches the
call left, dispatch checking it first; `p_rounds.jl` ends. It reads no source line by number.

| Build | Verdict | Log |
|---|---|---|
| julia `m305` 46468e4086, the fix | `PASS`, each case in 0.9 to 1.6 s | `logs/check-gate-fix.log`: `PASS n122`; `logs/gate-gate-fix-n122_member_queue_ends.log` |
| julia `m305` fe608c8e02, the fix after the review, with `inl_fault2` | `PASS` (`p_member` 12.3 s: the library's image made again first) | `logs/check-gate-fix2.log`: `PASS n122`; `logs/gate-gate-fix2-n122_member_queue_ends.log` |
| `next` 6e824067fa (`wt/c192-julia`'s build) | `FAIL`: `p_member` not ended in 120 s, `direct` and `mutual` a stack overflow after 48 s and 42 s, `used` and `fault` not ended in 120 s, `p_rounds` not in 300 s | `logs/gate-gate-6e82-n122_member_queue_ends.log`: `ERROR: LoadError: n122_member_queue_ends:` |
| `next` b56b254372 (W-194 merged; `julia-next`'s build) | `FAIL`, the same cases | `logs/gate-gate-next-n122_member_queue_ends.log` |

(The two `next` runs had the gate's loop assign `st, out` without `local`, which only warns; the fix's run has it.)

## 7. The checks (E-628)

| Check | On the fix (julia `m305` 46468e4086, TraitWorld 929d206) | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103; X14, Y6, Z9, N13, N14 the expected failures | `logs/check-fix.log`: `rows: 98 of 103` |
| the library's 26 files | 26 passed | `logs/check-fix.log`: `files: 26 passed` |
| every gate in force (157, n108 to n121 among them) | 156 of 157, `n75_load_compiles` failing as open issue 289 records | `logs/check-fix.log`: `gates: 156 passed, 1 failed` |
| the 9 stage gates | 9 of 9 | `logs/check-fix.log`: `stage gates: 9 passed` |
| gate n122 | pass (§6) | `logs/check-gate-fix.log` |
| (n119 to n121) | in force since W-194's merge, so among the 157; the run's pattern `wt:n1{19,20,21,22}_*` did not expand (`FAIL n1{19,20,21,22}_*.jl`, no such file), and n122 ran on its own | `logs/check-fix.log` |
| the ODE port's suite | passes | `logs/suites-fix.log`: `tde \| exit 0` |
| the forks' session check | passes | `logs/suites-fix.log`: `forks \| check_session: pass` |
| the four trimmed builds | 0 errors each; every output equal to the session's, PNGs equal: table 4,877,928 bytes, report 7,515,176, plot 7,128,688, ODE 6,787,632 | `logs/m-builds-fix.log`: `errors 0` |
| the same with the build's report (`JULIA_CLOSED_BUILD_REPORT=1`) | each build's rounds, types forgotten and instances as on julia `w194` (`../w194/logs/build/w166c-m-fixr-*.build.log`): table 1,093 instances, report 1,335, plot 1,148, ODE 1,303; the ODE build 1,141 flows against 1,139 there (W-194 saw the same spread between runs) | `logs/build/w166c-m-fixr-*.build.log`: `closed build:`, `instances 1` |

**The member checks counted before and after** (`JULIA_MEMBER_CHECKS_REPORT=1`, summed by `counts.sh`; before: julia
`m305` 7606fcdcf4, W-194's queue with the report alone):

| Run | Before | After (the fix) |
|---|---|---|
| the ODE port's suite (7 processes: the 6 that compile its images, and the test) | by the queue 113, at dispatch 150; passed 263, failed 0; left 0 | the same (113, 150; 263, 0; 0) |
| the library's 26 files (one process) | by the queue 58, at dispatch 109; passed 148, failed 19; left 0 | the same (58, 109; 148, 19; 0) |

Logs: `logs/suites-before.log`, `logs/suites-fix.log` (`member checks in 7 processes`); `logs/check-before.log`,
`logs/check-fix.log` (`libeach member checks`). **No member that a run uses goes unchecked:** in the ODE port's session
and the library's tests the bound leaves no use (`uses left past the bound 0`), so the queue checks the same members it
checked before, and the library's 19 failures are its tests of refused members. (The forks' session check prints no
report line: its sessions write elsewhere.)

**The binaries' sizes do not come from the bound** (the review of stage m305, F4): the member hook is not installed in
a trimmed build's process. The library loads from its image there, and Julia runs an image's `__init__` (which installs
the hook) only when the binary starts (`../m305-review/logs/build-fix-hook-hookcheck.build.log`: `TraitWorld's __init__
ran: false`; this stage's `logs/build-f10-next-faultmember.build.log` alike). So `jl_member_note_use` returns at its
first test there, on the fix as on `next`, and no build traced a member decision. The difference comes from elsewhere:
the system image or the compiler's own code, as W-194's three flows did. (Open issue 312: with no hook, a build checks
no member of its program at all.) The record of the sizes: they differ from julia `w194`'s builds of the same programs (`../w194/logs/m-builds-fix.log`) by
+1,088 (table), +14,328 (report), +14,784 (plot) and −10,072 bytes (ODE), more than W-194 saw between `next` and its fix
(within 2.3 KB). The ODE program built on `julia-next` (b56b254372) beside the fix (`logs/sym-ode-next.log`): the code is
nearly the same (text 861,761 against 861,741 bytes; 1,824 functions each, whose sizes agree but for two, 7 and 13 bytes
smaller); the difference is the serialized image data, `jl_system_image_data` 4,045,784 against 4,033,656 bytes (−12,128;
`nm -S`, `logs/sizes-ode.log`, by `sym.sh`, `sym2.sh`). The outputs are equal, and the instances and the verifier's output
are the same.

## 8. Choices (mine)

- **The chain by first discovery,** per (member type, set) the queue queues, as W-194's queue keeps it per instance: a
  member noted again by another check keeps the noter that queued it first. A member checked at dispatch has no entry
  unless a note queued it before: a value exists, so it is a root, as inference's frame for a call that runs is.
- **The noter is the check the task is in,** kept with the task (`jl_member_check_tasks`), so a note made by any
  inference inside a check, the library's own compiles among them, is that check's: inside a check is the task's state
  already (compiler §10.4).
- **A member's family is its type's name at its set,** the node an edge joins: a family's members are its instances, as
  a method's are its specializations. A pattern is coarser; its members of several names (an abstract type's subtypes)
  then repeat an edge only where their names do, which an infinite chain over finitely many names must.
- **The comparison `abstract_call_method`'s,** with its repeated-edge test, at a member's type rather than a signature:
  `type_more_complex(t, c, (c, noter), 1, tuple depth, 0)`. Without the edge test a legitimate nesting of families
  (`nest3`) would be compared and left; with it the queue stops where the edge first repeats.
- **A member past the bound checked at first use by dispatch,** typed as inferred, not refused and not checked by code
  the build inserts (§3; the decision log).
- **The call left keeps its edges, takes no constant propagation and is not consistent:** what it answers rests on the
  member's check, so no evaluation at compile time folds it; it may raise.
- **A member a call reaches under a runtime lock is queued whatever the bound:** the call runs there, so its member is
  used (compiler §10.4's locked path), noted by the check the task is in.
- **No count as a backstop,** as in W-194: the bound is inference's.
- **The report** `JULIA_MEMBER_CHECKS_REPORT` is a setting of the queue, as `JULIA_NAMED_INSTANCES_REPORT` is of the
  build's queue; `=2` its trace, which the oracle reads.
- **TraitWorld unchanged:** the hook's interface is the same; the bound is the runtime's and the compiler's.

## The runs

| Date | Run | Build | Result |
|---|---|---|---|
| 2026-12-19 | the build of the report | julia `m305` 7606fcdcf4 | `BUILD EXIT 0` (`wt/m305-build-1.stdout`) |
| 2026-12-19 | the probes; gate n122 | `next` 6e824067fa, b56b254372 | §4, §6 (`logs/probes-next.log`, `logs/gate-gate-*-n122_member_queue_ends.log`) |
| 2026-12-19 | before: the library's files, the ODE port's suite, `p_rounds.jl` traced | julia `m305` 7606fcdcf4 | §5, §7 |
| 2026-12-19 | the build of the fix | julia `m305` 46468e4086 | `BUILD EXIT 0` (`wt/m305-build-2.stdout`) |
| 2026-12-19 | the probes, `p_rounds.jl`, gate n122, the corpus, the gates, the library, the suites, the four builds (twice, once with the build's report) | the fix | §4 to §7 |

## 9. After the review

[The Opus review](../../../writeup/reviews/2026-12-19-m305.md): merge after changes. What was done with each finding:
- **F5, GC roots:** fe608c8e02 stores the member compared with and the noter's type and set into `jl_member_note_use`'s
  GC frame before `JL_UNLOCK`, and reads them there; the noter's values are promised rooted where they are read, with
  the reason (this task's own entry of `jl_member_check_tasks`, which only the task removes). The static check of GC
  roots (`sagc.sh`, `../w163/sagc.sh` with `julia-next`'s analyzer) over `gf.c` and `gc-stock.c`: **0 findings**
  (`logs/sagc-f5.log`: `checked: 2 files; findings: 0`); the globals rooted by both collectors (`logs/roots-f5.log`).
  Rebuilt (`BUILD EXIT 0`, `wt/m305-julia/tw-build.log`); the probe table 11 of 11 and gate n122 pass on it (§4, §6).
- **F2:** condition G as the logs show it (§4: noted again at a root; at dispatch, `inl_fault2`); `inl_fault2` and
  `inl_ok2` among the cases; `inl_fault2` in gate n122.
- **F1:** [open issue 310](../../../writeup/open-issues.md#5-implementation-and-measurements) (code run inside a check, the
  review's `foldgrow`); compiler §10.4's sentence on where the queue ends qualified; 305's resolution names 310.
- **F3:** open issue 307 rewritten with the review's `o307a`, `o307b` (AW refused where BW fails first; alike on `next`).
- **F4:** the sizes' statement (§7): the hook is not installed in a build's process.
- **F7:** open issue 311 (the call left stays in cached code; `fully_typed` true in both orders); §10.4 says the code is
  kept.
- **F10:** open issue 312, with one probe (E-633: `prog/faultmember.jl`, `build.sh`, on `next` b56b254372): **a closed
  build checks no member of its program where the library loads from its image.** The build exits 0 with 0 verifier
  errors, and the binary runs the faulty member's operation with no check, printing `3.0` where `gsz` is declared `::Int`;
  the session raises the member's `ImplementError` (`logs/build-f10-next.log`: `binary exit 0 "3.0"`;
  `logs/build-f10-next-faultmember.build.log`: `TraitWorld's __init__ ran: false`).
- **F11:** open issue 313 (a generated function's expansion that uses a member).
- **F8, F14:** compiler §10.4's "a member a run reaches is checked before its operation runs" and the decision row
  qualified where inference runs code, and by C-190.
- **F9:** the termination argument and its premise in the build note (compiler §10.4).
