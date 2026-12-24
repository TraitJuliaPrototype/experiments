#!/bin/bash
# chk1-review: assumed.jl with the packages of pkgs/ from images.     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this>
cd "$(dirname "$0")"; source ./common.sh; T=$(mktemp -d $W/chk1r-work/as.XXXX)
export JULIA_DEPOT_PATH=$T:$JULIA_DEPOT_PATH JULIA_LOAD_PATH="@:$PWD/pkgs:$AH/../ne8b/prefs-on:@stdlib"
{ header; $J --project=$LIB -e 'using RUse' 2>&1 | tail -40 | cut -c1-400; $J --project=$LIB assumed.jl 2>&1 | cut -c1-600; } > logs/assumed.log; rm -rf $T; cat logs/assumed.log
