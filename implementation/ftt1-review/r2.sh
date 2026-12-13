#!/bin/bash
# the review of FT-T1, round 2: rows U9 to U11, U8's first use, the invalidations at the load (heads and stage).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label>
R=/p/projects/coen/julia-trait-bound; H=$(cd "$(dirname "$0")" && pwd); ulimit -c 0; label=$1
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/wt/ftt1-julia/julia; LIB=$R/wt/ftt1-tw
L=$H/logs/r2-$label.log
echo "# r2 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/ftt1-julia log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)" > $L
export JULIA_DEPOT_PATH=$R/wt/ftt1-review-depot:$R/wt/ftt1-depot:$R/.julia-depot:
echo "## rows" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $H/../must-refuse/run.jl -v U9 U10 U11 >> $L 2>&1
echo "## U8's first use" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $H/diag_u8.jl >> $L 2>&1
for st in heads ftt1; do
  case $st in heads) JJ=$R/julia-next/julia; LL=$R/TraitWorld; DEP=$R/wt/ftt1-depot-mheads ;; ftt1) JJ=$J; LL=$LIB; DEP=$R/wt/ftt1-depot-mftt1 ;; esac
  echo "## invalidations at the load, $st" >> $L
  JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $JJ --startup-file=no --project=$LL $H/diag_load.jl >> $L 2>&1
done
cat $L | cut -c1-300
