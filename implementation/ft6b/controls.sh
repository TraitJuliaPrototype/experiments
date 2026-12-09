#!/bin/bash
# FT-6b: FT-6s controls on wt/ft3-julia (README), against the base: FT-6s final round ft6e (julia 3a79f46749,
# TraitWorld 6a87511), copied to logs/plain-base*.txt:
#   (a) plain code's inferred results (../ft3/plain_results.jl: every method of Base's and Core's exported functions at
#       its own signature), on this build, and with the library loaded (env_lib: ../ft3/env_lib, the library wt/ft3-tw);
#       compared with the head's build (label `base`, FT-6s ft6e);
#   (b) what the library's late load ends of a plain session (../w134/plain.jl late).
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/ft6b/controls.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); L=$H/logs; label=$1; F3=$R/experiments/implementation/ft3
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
export JULIA_DEPOT_PATH=$R/wt/ft3-depot:$TW_ROOT/.julia-depot:
J=$R/wt/ft3-julia/julia; out=$L/controls-$label.log
echo "# FT-6b controls $label $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/ft3-julia log -1 --format=%h) tw $(git -C $R/wt/ft3-tw log -1 --format=%h)" > "$out"
$J --startup-file=no "$F3/plain_results.jl" "$L/plain-$label.txt" >> "$out" 2>&1
$J --startup-file=no --project="$F3/env_lib" "$F3/plain_results.jl" "$L/plain-$label-lib.txt" lib >> "$out" 2>&1
if [ "$label" != base ]; then
  echo "(a) base vs $label: $(python3 "$F3/compare.py" "$L/plain-base.txt" "$L/plain-$label.txt")" >> "$out"
  echo "(a) base vs $label, with the library: $(python3 "$F3/compare.py" "$L/plain-base-lib.txt" "$L/plain-$label-lib.txt")" >> "$out"
fi
echo "(a) $label vs $label with the library: $(python3 "$F3/compare.py" "$L/plain-$label.txt" "$L/plain-$label-lib.txt")" >> "$out"
CSV=$R/experiments/interfaces/App/data/sample.csv
$J --startup-file=no --project="$F3/env_lib" -e 'using CSV, DataFrames, TraitWorld' >> "$out" 2>&1
echo "(b) w134/plain.jl late:" >> "$out"
$J --startup-file=no --project="$F3/env_lib" "$R/experiments/implementation/w134/plain.jl" "$CSV" late >> "$out" 2>&1
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$out"
cat "$out"
