#!/bin/bash
# the review of FT-T1: one diagnostic script on julia ftt1, TraitWorld ftt1.   tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <script.jl> <label>
R=/p/projects/coen/julia-trait-bound; H=$(cd "$(dirname "$0")" && pwd); ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$R/wt/ftt1-review-depot:$R/wt/ftt1-depot:$R/.julia-depot:
L=$H/logs/$(basename $1 .jl)-$2.log
echo "# $1 $2 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/ftt1-julia log -1 --format=%h) TraitWorld $(git -C $R/wt/ftt1-tw log -1 --format=%h)" > $L
nice -n 10 $R/wt/ftt1-julia/julia --startup-file=no --project=$R/wt/ftt1-tw $H/$1 >> $L 2>&1
cat $L
