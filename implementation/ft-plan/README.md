# The probes of the implementation plan for fully typed packages (2026-12-09)

The scripts and outputs behind §10 of [the implementation plan](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
for [the proposed design of fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages.md). A Fable agent wrote and ran them.

- `common.jl`: helpers the probes include.
- `probeA.jl` to `probeD.jl` (and `probeC2.jl`), each with its `.out`: a "no method" as `Core.throw_methoderror` in the optimized code;
  a singleton stand-in folding `===`; Base's containers at a stand-in; Base's default `show`; the session's sense at Base's
  `push!` and `setindex!`; Base's own methods against proposed declarations. Single runs on compute nodes, counts only;
  julia `next` built at f22e746d55 with local changes (head 9b73c8eb01).

How to run: `source env.sh`, then on a compute node (`tools-local/onnode.sh`) pass the script inline, `julia-next/julia -e "$(cat <probe>.jl)"`
(the compute nodes do not see the session's `/tmp`), with `--project=TraitWorld` where the probe loads the library.
A number taken into the evidence needs its registry row and a run of its own.
