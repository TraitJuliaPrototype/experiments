#!/bin/bash
# the target session, `next` and this stage by turns, <rounds> times after one that warms the caches; logs/<set>/, then logs/times-<set>.txt
#     tools-local/onnode.sh -c 4 -m 30G -t 3:00:00 -- env ENGINE=off STORE=1 FILL=prompt bash <this> <set> [rounds]
# The store of checks is emptied first. FILL=prompt: only the round that warms, a prompt session, fills it. FILL=script: ../kept/binary.jl fills it in both arms before that round.
D=$(cd "$(dirname "$0")" && pwd); export SET=$1 DSET=$1 ENGINE=${ENGINE:-off}; r=${2:-5}
for a in next join; do ( export STAGE=$a; source $D/common.sh; C=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks; rm -rf $C; $J --project=$WORK -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations' > /dev/null 2>&1
  [ "$FILL" = script ] && { mkdir -p $TMPDIR/fill-$SET-$ARM; cp $W/whole-root/work/*.csv $TMPDIR/fill-$SET-$ARM/; cd $TMPDIR/fill-$SET-$ARM; $J --project=$WORK $I/kept/binary.jl $TMPDIR/fill-$SET-$ARM; } ) & done; wait
for k in $(seq 0 $r); do for a in $([ $((k % 2)) = 0 ] && echo join next || echo next join); do STAGE=$a bash $D/session.sh $k; done
  # (the first quick build of a depot also starts the image of the program's packages, some minutes in the background: it is waited for, else the next round measures its load)
  for w in $(seq 900); do pgrep -u $USER -f "join-depot/$SET-[a-z]*-$ENGINE/quick" > /dev/null || break; sleep 1; done; done
SET=$SET python3 $D/times.py next-$ENGINE join-$ENGINE | tee $D/logs/times-$SET.txt
