#!/bin/bash
# loads.sh: the library's load, seven times in a new process each, without and with the kept code in its image (a depot each), then the target program's first check
source "$(dirname "$0")/env.sh"; head_of; D=${JULIA_DEPOT_PATH}
for v in without with; do
  [ $v = without ] && { export JULIA_TW_NO_KEPT=1 JULIA_DEPOT_PATH=$R/wt/keep-depot-without:$D; mkdir -p $R/wt/keep-depot-without; } || { unset JULIA_TW_NO_KEPT; export JULIA_DEPOT_PATH=$R/wt/keep-depot-with:$D; mkdir -p $R/wt/keep-depot-with; }
  s=$SECONDS; $J --startup-file=no --project=$WORK -e 'using TraitWorld' ; echo "$v: precompiled in $((SECONDS - s)) s"
  for i in 1 2 3 4 5 6 7; do $J --startup-file=no --project=$WORK $KH/load.jl; done
  COUNT=1 $J --startup-file=no --project=$WORK $KH/load.jl
  cd $WORK; [ "${ASK:-1}" = 1 ] && $J --startup-file=no --project=$WORK $KH/ask.jl
done
