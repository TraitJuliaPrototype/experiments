#!/bin/bash
# m494 (E-875): the reproduction of stage m391 (defrace.jl: two tasks run blocks with a failing member, the main task
# defines a method or a global again and again), <K> processes a row.      race.sh <label> <julia tree> <K> <seconds>
R=$TW_ROOT; H=$R/wt/m494-exp/implementation/m494; L=$H/logs/race-$1.log; D=$R/wt/m494-depot-r-$1; mkdir -p $D/pkgs
ln -sfn $R/TraitWorld $D/pkgs/TraitWorld; ln -sfn $H/prog/pkgs/RP $D/pkgs/RP
export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH=$D/pkgs:@stdlib
echo "# race $(date -Is) $(hostname) julia $2 $(git -C $R/$2 log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
$R/$2/julia --startup-file=no -e 'using RP' >> $L 2>&1
for w in define global; do for k in $(seq $3); do echo "$w $k exit: $(timeout 200 $R/$2/julia -t 4,0 --startup-file=no $H/prog/defrace.jl $4 $w 2>&1 | grep -a 'defrace\|rror' | head -2 | cut -c1-160)" >> $L & done; wait; done; cat $L
