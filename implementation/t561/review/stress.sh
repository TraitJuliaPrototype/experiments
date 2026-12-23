#!/bin/bash
# TREE=.. stress.sh <first> <last>
source "$(dirname "$0")/env.inc"; cd $H; o=logs/stress-$ARM.log; header > $o; D=$R/wt/t561-depot/rv/stress-$ARM; rm -rf $D; mkdir -p $D; export JULIA_DEPOT_PATH=$D/depot:$JULIA_DEPOT_PATH JULIA_LOAD_PATH="@:$D/pkgs:@stdlib"
$J stress.jl write $D/pkgs; $J -e 'using StU1, StU2, StU3, StU4' 2>&1 | grep -A4 ERROR; $J -e 'using StJ1, StJ2, StJ3, StJ4, StJ5, StJ6' 2>&1 | grep -A4 ERROR
seq $1 $2 | xargs -P 2 -I{} bash -c 'timeout -k 5 600 $J -t 8 stress.jl run {} 2> '$D'/{}.e || echo "seed {} exit WRONG $(grep -am1 -E "signal|ERROR" '$D'/{}.e | cut -c1-200)"' >> $o; rm -rf $D; cut -c1-300 $o | tail -${N:-24}
