# W-179 to W-189: the night of 2026-12-05

Probes and logs of the work items W-179 to W-189 (the deviations of correctness, speed and caching, and what users
notice). Each probe runs on a compute node (`tools-local/onnode.sh`).

- `probe.jl`: an owner-only function's caller and its CodeInstance (C-130).
- `t104.jl`: a plain caller that inlines a method in fully typed mode runs its check.
- `n32probe.jl`: the instances a membership's walk keeps for a method at `X...`.
- `logs/gates-build2.log`, `logs/gates-build3.log`: every gate on julia `next` 1ffa33d903 and cb2b43514a;
  `logs/lib-build2.log`, `logs/lib-build3.log`: the library's suite.
