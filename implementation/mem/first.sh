#!/bin/bash
# first.sh [n]: the base (`BASE`, drops) and this stage by turns, n times: a new session's first check of the target program and of a second one, and a new session's first quick
# binary (../kept/ask.jl, binary.jl), the stores of both filled before. After target.sh of both sides, whose projects it uses
#   tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <here>/first.sh 3
M=$(cd "$(dirname "$0")" && pwd); N=${1:-3}; K=$M/../kept
side() { ARM=$1; source $M/built.sh; source $M/env.sh; export JULIA_SESSION_STORE=1 TMPDIR=$R/wt/mem-tmp; P=$W/target-$ARM; D=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks; cd $P/built; }
wait_store() { for k in $(seq 300); do ls $D/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; }
strip() { sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g' | grep " ms"; }
for a in ${BASE:-drops} mem; do side $a; head_of; $J --startup-file=no --project=$P/env $K/ask.jl > /dev/null 2>&1; wait_store; $J --startup-file=no --project=$P/env $K/binary.jl $P/quick > /dev/null 2>&1; wait_store; ls -l $D | awk '{print $5, $9}' | grep "so\|sigs"; done
for i in $(seq $N); do for a in ${BASE:-drops} mem; do side $a; echo "== $a: load $(cut -d' ' -f1 /proc/loadavg)"
  $J --startup-file=no --project=$P/env $K/ask.jl 2>&1 < /dev/null | strip | tr '\n' ' '; echo; wait_store
  $J --startup-file=no --project=$P/env $K/binary.jl $P/quick 2>&1 | strip; wait_store; done; done
