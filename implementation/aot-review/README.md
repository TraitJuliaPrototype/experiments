# The probes of the review of G-6's composing claim (2026-12-09)

The scripts and outputs behind [the review](../../../writeup/reviews/2026-12-09-aot-composing-goal.md) of open issue 273
(the claim that fully typed packages compose into a program that builds ahead). A Fable agent wrote and ran them.

- `probe1.jl` to `probe5.jl`, each with its `.out`: 52 verdicts of `TraitWorld.fully_typed`, the closed build's own
  check run in a session, on small trait packages and on TraitTables handed column types it never saw. Single runs on
  compute nodes (QoS standby); `julia-next` 3d43eecdcc, TraitWorld a12c531, TraitTables e1ec1f4.
- `audit_static.jl` with `.out`: a static count over the ports' sources (parse only), a heuristic lower bound of their
  methods with a free `where` variable, or an untyped or abstract-typed argument. Not the audit tool open issue 273 asks for.

How to run: `source env.sh`, then `julia-next/julia --project=TraitWorld <probe>.jl` on a compute node
(`tools-local/onnode.sh`). The review's §6 lists each case and its result. A number taken into the evidence needs its
registry row and a run of its own.
