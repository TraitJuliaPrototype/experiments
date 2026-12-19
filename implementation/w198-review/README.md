# w198-review: the Opus review's probes of stage w198 (W-198, open issue 314)

The review of W-198 before its merge: the member check reads the contract of Base's sets whose contract is the declared
signatures that name them (`Equatable`, `BoolLike`) wherever a member is checked (traits §10.4, §5.10, §4.5). The
review itself: `writeup/reviews/2026-12-19-w198.md` in the design repository, branch `w198-review`. No registry row: the
probes are a review's spot checks of minutes, cited by the review.

- **Heads:** julia `w197` d5d6167518 (`wt/w197-julia`, as built) with TraitWorld `w198` 47e4f2b (`wt/w198-tw`), "the
  fix"; julia `next` fe608c8e02 with TraitWorld `unified` 929d206. Experiments `w198` 554d493a (this branch is off it).
- **Where:** compute nodes csp14c01, csp14c02 (QoS standby), 4 cores, one run each; depots `wt/w198-review-depot/`.

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- …`):

    bash experiments/implementation/w198-review/run.sh probes fix wt/w197-julia wt/w198-tw   # eqmixed, declcache, portcheck: logs/probes-fix.log
    bash experiments/implementation/w198-review/run.sh gates <label> <julia tree> <library tree>  # n125, n126 as committed: logs/gates-<label>.log

`prog/portsupers.jl` ran alone (`logs/portsupers-fix.log`, its header holds the command's heads). `env_fix/` is
`../w198/env_demo`, moved here.

## Results (2026-12-19)

| Probe | Log | Result |
|---|---|---|
| gates n125, n126 on `next` | `logs/gates-next.log` | both FAIL: n125 `f(1//2) is ImplementError`, `@implement Key Fuzzy: accepted`, `keyself(KFam(1)): true`; n126 `Rational members noted at Equatable: 0` (no hook in the build's process, open issue 312) |
| gates n125, n126 on the fix | `logs/gates-fix.log` | both PASS (15 s, 86 s): 637 pairs, 0 failed; the build `passed 53, failed 0` |
| `eqmixed.jl`: a member whose `==` at another member (`Int`) may be `missing` | `logs/probes-fix.log` | `@implement Base.Equatable M2` **accepted**; `g(M2(1), 2)` at a method at `Equatable` returns `missing`, inferred `Union{Missing, Bool}` |
| `declcache.jl`: the declared functions kept per world | `logs/probes-fix.log` | a function `@declare`d after a kept list is in the list; a module's definition moves the world; the steady check 0.06 ms by the stage's median, the first in a new world the walk |
| `portcheck.jl`: the open sets of every loaded module; the ports' memberships checked | `logs/probes-fix.log` | 48 open sets loaded: 21 in `basemembers.jl`'s `base_sets()`, the other 27 the ports' own (ODECore 18, TraitIndexing 4, TraitNonlinearSolve 2, TraitArrayTools, TraitCSV, TraitTables 1 each): no set of Base's submodules or the standard libraries is missed. The ports' memberships: 20 concrete pairs checked, 0 failed; the supertrait check reaches none |
| `portsupers.jl`: the supertraits of the ports' sets | `logs/portsupers-fix.log` | 27 sets, none with a supertrait: none reaches `Equatable` or `BoolLike` |
