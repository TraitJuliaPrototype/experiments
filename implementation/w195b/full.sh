#!/bin/bash
# W-195b (E-670): the full oracle matrix on julia `next` (julia-next, d5d6167518) and TraitWorld `unified` (47e4f2b),
# with the tool as fixed in W-195b, in a job of 16 cores.
#     tools-local/onnode.sh -c 16 -t 1:30:00 -m 64G -- bash experiments/implementation/w195b/full.sh [label]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
O=$H/../../tools/oracles; label=${1:-full-next}
OUT=$H/runs/$label DEPOT=wt/w195a-depot-next bash $O/oracles.sh julia-next $label
