#!/bin/bash
# TREE=... held.sh
source "$(dirname "$0")/env.inc"; cd $H; D=$(mktemp -d -p $R/wt/t561-depot/rv); trap 'rm -rf $D' EXIT
export JULIA_DEPOT_PATH=$D/depot:$JULIA_DEPOT_PATH JULIA_LOAD_PATH="@:$D/pkgs:@stdlib"
{ header; $J held.jl write $D/pkgs; $J -e 'using HeldT, HeldU, HeldJ; using HeldV' 2>&1 | grep -i error
for k in "J U" "J warm U" "late warm U" "V U" "U J"; do $J ${FIX:+-L held$FIX.jl} held.jl $k 2>&1 | grep -v "Warning: @implement\|^└ @"; done; } 2>&1 | tee logs/held$FIX-$ARM.log | cut -c1-300
