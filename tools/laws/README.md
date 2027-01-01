# laws: does a Julia build keep the laws of types and memberships?

Status: a first running version (stage `laws`, E-1024). Draws small worlds of declarations, types and values, asks each law of a build, makes each violation small, and asks v1.13.2 whether it is plain Julia's.

    tools-local/onnode.sh -c 16 -- bash experiments/tools/laws/laws.sh <julia tree> <TraitWorld tree | plain> [--time 60] [--seed 1] [--jobs 6]

Next: `expected.jl`, the known faults, `--all`, the deep run.
