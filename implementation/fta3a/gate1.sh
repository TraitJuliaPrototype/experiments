#!/bin/bash
# FT-A3 (a): one gate, its whole output kept: bash gate1.sh <label> <gate file> [julia tree] [depot]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; g=$2; JT=${3:-wt/fta3a-julia}; DEP=${4:-wt/fta3a-depot}
export JULIA_DEPOT_PATH=$R/$DEP:$R/.julia-depot:
L=$H/logs/gate-$label.log
proj=$R/experiments/implementation; grep -q '^# project: TraitWorld' $g && proj=$R/wt/fta3a-tw
echo "# gate $g $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $JT $(git -C $R/$JT log -1 --format=%h) depot $DEP" > $L
nice -n 10 $R/$JT/julia --startup-file=no --project=$proj $g >> $L 2>&1; echo "exit $?" >> $L
tail -40 $L
