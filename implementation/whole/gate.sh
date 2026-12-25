#!/bin/bash
# one gate as the oracles run it, in the arm STAGE (base: the merged library); logs/gate-<name>-<stage>.log
#     [STAGE=base] tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash <this> <gate…>
ENGINE=off; source "$(dirname "$0")/common.sh"; export JULIA_DEPOT_PATH=$W/whole-depot/gates-$STAGE:$R/.julia-depot: TW_ROOT=$ROOT
for g in "$@"; do f=$(ls $I/gates/${g}_*.jl); s=$(date +%s); { header; $J --project=$ROOT/TraitWorld $f 2>&1; echo "exit $?"; } > $AH/logs/gate-$g-$STAGE.log
  echo "$g $STAGE $(tail -1 $AH/logs/gate-$g-$STAGE.log) $(( $(date +%s) - s )) s"; done
