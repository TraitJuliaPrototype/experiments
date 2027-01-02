#!/bin/bash
# the model's own tools (../../formal) on one arm, their logs here:   A=open  tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> differ
#   ... -- bash <this> lake                                          builds the model's programs in scratch's caches (once)
#   ... -c 24 -t 2:00:00 -- bash <this> compare <seed> <parts> <programs in a part>      logs/compare-<arm>-<seed>.log
source "$(dirname "$0")/common.sh"; F=$(realpath $H/../../formal); export FORMAL_TMP=$S/formal-$A LOGS=$H/logs/formal-$A; mkdir -p $LOGS
case $1 in
  lake) source $F/env.sh; cd $F && lake build Formal compare ;;
  compare) bash $F/compare.sh seed$2 $2 $3 $4; tail -n 3 $LOGS/seed$2.log ;;
  *) bash $F/build/run.sh $1; grep -v "^WARNING\|Julia 1.12 has\|This code m\|This code will\|^Hint: Add\|^To make this" $LOGS/$1.log > $LOGS/$1.tmp; mv $LOGS/$1.tmp $LOGS/$1.log; tail -n 2 $LOGS/$1.log ;;
esac
