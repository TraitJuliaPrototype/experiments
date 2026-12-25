#!/bin/bash
# the first check of the target program in a new session, and the first quick binary (../kept/ask.jl, binary.jl; ../kept/turns.sh with this stage's arms), `next` and this
# stage by turns; logs/first-<engine>.log
#     [ENGINE=on] tools-local/onnode.sh -c 4 -m 30G -t 1:30:00 -- bash <this> [rounds]
D=$(cd "$(dirname "$0")" && pwd); N=${1:-7}; export ENGINE=${ENGINE:-off} STORE=1 DSET=first; K=$D/../kept
arm() { export STAGE=$1; source $D/common.sh; C=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks; T=$TMPDIR/first-$ARM; mkdir -p $T; cp -n $W/whole-root/work/*.csv $T/; cd $T; }
quiet() { for k in $(seq 600); do ls $C/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; }
{ for a in next join; do arm $a; header; $J --project=$WORK $K/ask.jl > /dev/null 2>&1; quiet; $J --project=$WORK $K/binary.jl $T > /dev/null 2>&1; quiet; done
  for i in $(seq $N); do for a in $([ $((i % 2)) = 0 ] && echo join next || echo next join); do arm $a; echo "== $a $i: $($J --project=$WORK $K/ask.jl 2>&1 < /dev/null | grep ' ms' | tr '\n' ' ')"; quiet
    echo "== $a $i: $($J --project=$WORK $K/binary.jl $T 2>&1 < /dev/null | grep ' ms' | tr '\n' ' ')"; quiet; done; done; cat /proc/loadavg; } > $D/logs/first-$ENGINE.log 2>&1
