#!/bin/bash
# w316-review (E-682): prog/appdump.jl for the report program on one julia tree (after sizes.sh: its depot's images).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash <this> <label> <julia tree>     (logs/appdump-<label>-report.txt.gz)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; J=$T/julia; P=$R/experiments/implementation/w156/env_demo
export JULIA_DEPOT_PATH=$R/wt/w316r-depot/sizes-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
D=$(mktemp -d -p $R/wt/w316r-depot)
(cd $D && timeout 900 nice -n 10 $J -t 1 --startup-file=no --project=$P $H/prog/appdump.jl $H/logs/appdump-$label-report.txt $R/experiments/implementation/w135/apps/report.jl $R/experiments/interfaces/App/data/sample.csv $D/s.png 2>&1 | tail -3)
gzip -f $H/logs/appdump-$label-report.txt; rm -rf $D
