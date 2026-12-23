#!/bin/bash
# TREE=... vcall.sh
source "$(dirname "$0")/env.inc"; cd $H; D=$(mktemp -d -p $R/wt/t561-depot/rv); trap 'rm -rf $D' EXIT
export JULIA_DEPOT_PATH=$D/depot:$JULIA_DEPOT_PATH JULIA_LOAD_PATH="@:$D/pkgs:@stdlib"
{ header; $J vcall.jl write $D/pkgs; $J -e 'using VcT, VcU, VcJ' 2>&1 | grep -i error; for k in "J U" "U J"; do $J vcall.jl $k 2>&1 | grep -v "Warning: @implement\|^└ @"; done; } 2>&1 | tee logs/vcall-$ARM.log | cut -c1-300
