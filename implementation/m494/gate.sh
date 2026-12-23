#!/bin/bash
# m494 (E-875): gate n220, <times> times side by side, on a julia tree.     gate.sh <label> <julia tree> <times>
#     tools-local/onnode.sh -c 16 -m 48G -t 0:20:00 -- bash <this> next wt/m368-julia 4
R=$TW_ROOT; X=$R/wt/m494-exp/implementation; L=$X/m494/logs/n220-$1.log; D=$R/wt/m494-depot-$1; mkdir -p $D
export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true
echo "# n220 $(date -Is) $(hostname) julia $2 $(git -C $R/$2 log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
$R/$2/julia --startup-file=no --project=$R/TraitWorld -e 'using TraitWorld' >> $L 2>&1
for i in $(seq $3); do { o=$($R/$2/julia --startup-file=no --project=$R/TraitWorld $X/gates/n220_world_moves_in_inference.jl 2>&1); echo "run $i exit $?: $(echo "$o" | grep -E 'wrong:|OK|ERROR' | tr '\n' '|')" >> $L; } & done; wait; cat $L
