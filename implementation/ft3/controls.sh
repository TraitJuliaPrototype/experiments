#!/bin/bash
# FT-3's controls (W-192; the implementation plan §4 FT-3), on a compute node:
#   (a) plain code's inferred results: every method of Base's and Core's exported functions at its own signature, on
#       the FT-3 build and on its parent `next` (julia-next, the same parent commit), compared line by line; and on the
#       FT-3 build with the library loaded first;
#   (b) the library's late load ends no plain code: w134/plain.jl `late` (upstream CSV and DataFrames, plain), with the
#       FT-3 library (env_lib here: w134's environment with TraitWorld at wt/ft3-tw), in a depot of its own stacked
#       before the shared one.
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/ft3/controls.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); L=$H/logs; label=$1
source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
export JULIA_DEPOT_PATH=$R/wt/ft3-depot:$TW_ROOT/.julia-depot:
mkdir -p "$R/wt/ft3-depot"
FT=$R/wt/ft3-julia/julia; NX=$R/julia-next/julia
echo "# FT-3 controls $label $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | ft3 $(git -C $R/wt/ft3-julia log -1 --format=%h) tw $(git -C $R/wt/ft3-tw log -1 --format=%h) | next $(git -C $R/julia-next log -1 --format=%h)" > "$L/controls-$label.log"
$NX --startup-file=no "$H/plain_results.jl" "$L/plain-next.txt" >> "$L/controls-$label.log" 2>&1
$FT --startup-file=no "$H/plain_results.jl" "$L/plain-ft3.txt" >> "$L/controls-$label.log" 2>&1
$FT --startup-file=no --project="$H/env_lib" "$H/plain_results.jl" "$L/plain-ft3-lib.txt" lib >> "$L/controls-$label.log" 2>&1
echo "(a) next vs ft3: $(python3 "$H/compare.py" "$L/plain-next.txt" "$L/plain-ft3.txt")" >> "$L/controls-$label.log"
echo "(a) ft3 vs ft3 with the library: $(python3 "$H/compare.py" "$L/plain-ft3.txt" "$L/plain-ft3-lib.txt")" >> "$L/controls-$label.log"
CSV=$R/experiments/interfaces/App/data/sample.csv
$FT --startup-file=no --project="$H/env_lib" -e 'using CSV, DataFrames, TraitWorld' >> "$L/controls-$label.log" 2>&1   # the images, written first
echo "(b) w134/plain.jl late:" >> "$L/controls-$label.log"
$FT --startup-file=no --project="$H/env_lib" "$R/experiments/implementation/w134/plain.jl" "$CSV" late >> "$L/controls-$label.log" 2>&1
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$L/controls-$label.log"
cat "$L/controls-$label.log"
