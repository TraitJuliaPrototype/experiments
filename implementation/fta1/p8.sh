#!/bin/bash
# FT-A1: probe P8 (rule 8a) under 11, 7, 0, as an image (a fresh depot per run) and in a session.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/${JT:-wt/fta1-julia}/julia; L=$H/logs/p8-$label.log
echo "# p8 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/${JT:-wt/fta1-julia} log -1 --format=%h)" > $L
for m in 11 7 0; do for mode in image session; do
  D=$R/wt/fta1-depot-p8-$m-$mode; rm -rf $D; mkdir -p $D
  JULIA_DEPOT_PATH=$D:$R/wt/fta1-depot:$R/.julia-depot: JULIA_MEMBERSHIP_MOVE1=$m nice $J --startup-file=no --project=$R/wt/fta1-root/experiments/implementation $H/probes/p8.jl $mode >> $L 2>&1
  echo "exit $?" >> $L; rm -rf $D
done; done
grep -E "^(#|P8|  |exit [1-9])" $L
