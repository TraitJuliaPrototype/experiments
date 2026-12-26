#!/bin/bash
# n86seeds.sh <side> <name>: gate n86 with the bounds engine on, six times, each with another order of the matches of which neither is more specific (finding 1090)
R=/p/projects/coen/julia-trait-bound; ME=$R/wt/memr-exp/implementation/memr; export SIDE=$1; source $ME/env.sh; ulimit -c 0
mkdir -p $ME/logs/n86; export JULIA_DEPOT_PATH=/p/tmp/$USER/tw/memr/depot-n86-$SIDE:$(cut -d: -f2- <<< $JULIA_DEPOT_PATH) JULIA_LOAD_PATH="@:$ME/../ne8b/prefs-on:@stdlib"
for i in 0 1 2 3 4 5; do ( export SEED=$i; time timeout 240 $J --startup-file=no --project=$TWP $ME/n86seeds.jl ) > $ME/logs/n86/$2-$i.log 2>&1 & done; wait
