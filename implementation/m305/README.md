# W-196 (m305): the member queue that ends at a growing member (open issue 305; compiler §10.4; E-626 to E-628)

A small stage for [open issue 305](../../../writeup/open-issues.md#5-implementation-and-measurements), found by W-194's
step on the pattern ([its README](../w194/README.md) §5): the member queue never ends at a member whose operation's code
reaches a member one level deeper, in a session's code that runs.

- **The defect:** the member queue of [compiler §10.4](../../../writeup/reference/compiler.md#104-the-member-hook) is a
  worklist whose items each start an inference of their own. Its only bound was one answer per (member type, set).
- **The fix** (julia `m305`): the queue is bounded as inference bounds a recursion, as W-194 bounded the build's queue.
  A member past the bound is checked at its first use by dispatch.
- **Status:** RESULTS PENDING.

## How to run

All on compute nodes (`tools-local/onnode.sh`), from the workspace root:

    bash experiments/implementation/m305/probes.sh <label> <julia tree> [cases…]   # E-626: the probe table, with its oracle
    bash experiments/implementation/m305/rounds.sh <label> <julia tree>            # E-627: p_rounds.jl, traced
    bash experiments/implementation/m305/check.sh <label> corpus lib all 'wt:n1{19,20,21,22}_*'   # E-628 (JT, DEPOT)
    bash experiments/implementation/m305/suites.sh <label> [tde forks nd]          # E-628 (JT)
    bash experiments/implementation/m305/mbuilds.sh <label>                        # E-628: the four trimmed builds (JT)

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
