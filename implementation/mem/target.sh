#!/bin/bash
# target.sh <MEM> [log]: target.jl in the project of the target session, on the workspace's merged library and ports
#   tools-local/onnode.sh -c 4 -m 40G -t 40:00 -- bash <here>/target.sh pre
source "$(dirname "$0")/env.sh"; mode_of $1; export MEM_NAMES=1; L=$H/logs/target-${2:-${ARM:-$1}}.log
P=$W/target${ARM:+-$ARM}; mkdir -p $P/env $P/$1; for d in TraitCSV TraitTables TraitMakie TraitDifferentialEquations TraitWorld; do ln -sfn $R/$d $P/$d; done; ln -sfn $TWP $P/TraitWorld
[ -e $P/env/Manifest.toml ] || cp $R/wt/sc2-root/work/{Project,Manifest}.toml $P/env/; cp $R/wt/sc2-root/work/*.csv $P/$1/; cd $P/$1
{ head_of; $J --startup-file=no --project=$P/env -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics'; $J --startup-file=no --project=$P/env $H/target.jl $P/$1
echo "=== the build's log"; grep "^MEM\|^TRIP\|^NONOTES\|saturated:\|rror" $P/$1/decay-$MEM.log; } > $L 2>&1; grep -v "^MEMBER" $L | cut -c1-260
