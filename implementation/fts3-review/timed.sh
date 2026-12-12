#!/bin/bash
# The review of FT-S3, probe W on the stage's build: TableCore 3 runs, ODECore 2 runs, in a session each.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label>
R=/p/projects/coen/julia-trait-bound; E=$(cd "$(dirname "$0")/../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/wt/fts3-julia/julia; H=$E/implementation/fts3-review; L=$H/logs/timed-$label.log
echo "# timed $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/fts3-julia log -1 --format=%h) TraitWorld $(git -C $R/wt/fts3-tw log -1 --format=%h)" > $L
JULIA_DEPOT_PATH=$R/wt/fts3-depot-fts3:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$E/implementation/fts3/env-tables-fts3 $H/timed.jl TraitTables TableCore 3 >> $L 2>&1
JULIA_DEPOT_PATH=$R/wt/fts3-depot-fts3:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$E/implementation/fts3/env-odecore-fts3 $H/timed.jl ODECore ODECore 2 >> $L 2>&1
cat $L
