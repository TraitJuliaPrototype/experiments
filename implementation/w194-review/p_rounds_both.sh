#!/bin/bash
# W-194 review (E-625): p_rounds_trace.sh on the fix and on next.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:45:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd)
bash $H/p_rounds_trace.sh fix wt/w194-julia
bash $H/p_rounds_trace.sh next julia-next
