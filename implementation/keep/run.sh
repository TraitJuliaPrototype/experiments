#!/bin/bash
# run.sh: probe.jl in the trees of stage quick (TraitWorld a36cf95, julia 38e69505a4), twice, side by side
R=/p/projects/coen/julia-trait-bound; H=$(cd "$(dirname "$0")" && pwd); hostname; date -Is; cat /proc/loadavg
for i in 1 2; do $R/experiments/implementation/quick2/j.sh $H/probe.jl > $H/logs/probe-$i.log 2>&1 & done; wait
