#!/bin/bash
# The gates of this stage and n293 (or those a pattern names) on the stage and on the base, side by side: logs/gates-<arm>.log
#     tools-local/onnode.sh -c 12 -m 60G -t 1:00:00 -- bash <this> [pattern]
D=$(cd "$(dirname "$0")" && pwd); export PAT=${1:-n29[389]_*.jl n30[01]_*.jl}
for ARM in stage base; do ( export ARM ENGINE=${ENGINE:-off}; source $D/common.sh; o=$AH/logs/gates-$ARM.log; header > $o; $J --project=$LIB -e 'using TraitWorld' >/dev/null 2>&1
  for g in $(cd $I/gates; ls $PAT); do ( s=$(date +%s); $J --project=$LIB $I/gates/$g > $o.$g 2>&1; e=$?; { echo "== $(basename $g .jl): exit $e, $(( $(date +%s) - s )) s"; cut -c1-400 $o.$g | tail -40; } >> $o; rm $o.$g ) & done; wait ) & done; wait
