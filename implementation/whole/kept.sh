#!/bin/bash
# a verdict about a module typed whole, in a new session that loads what an earlier session's checks left, against one from nothing, two processes: probes/kept.jl.
# The store of checks is emptied; session 1 asks and leaves its image; session 2 (compared) loads it; a third process keeps nothing. logs/kept-<arm>.log
#     [ENGINE=on] tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- bash <this>
export STORE=1; source "$(dirname "$0")/common.sh"; D=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks; T=$TMPDIR/kept-$ARM; rm -rf $T $D; mkdir -p $T; cd $WORK
wait_writer() { for k in $(seq 1200); do ls $D/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; }
{ header; $J --project=$WORK -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' 2>&1 | tail -2 | cut -c1-200
  for s in first second; do SIDE=keep ANSWERS=$T/$s $J --project=$WORK $AH/probes/kept.jl 2>&1; echo "exit $?"; wait_writer; done; tail -2 $D/writer.log; ls -l $D | grep "so$" | awk '{print $5, $9}'
  SIDE=never ANSWERS=$T/never $J --project=$WORK $AH/probes/kept.jl 2>&1; echo "exit $?"
  [ "$(grep -c "image loaded: none" $AH/logs/kept-$ARM.log)" = 2 ] || echo "VOID: the second session loaded no image, or another one did"
  echo "== the second session against nothing kept"; python3 -I $I/kept/sides.py $T/second $T/never; echo "== the first session against nothing kept"; python3 -I $I/kept/sides.py $T/first $T/never
  for k in bounds closed at; do echo "$k questions $(tr '\036' '\n' < $T/never | grep -ac "^$k ")"; done; } > $AH/logs/kept-$ARM.log 2>&1
