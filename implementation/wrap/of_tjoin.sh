#!/bin/bash
# A script of stage `tjoin`, unchanged, on an arm of this stage (a directory of links whose `common.sh` is this stage's): logs/tjoin/.   A=<arm> tools-local/onnode.sh … -- bash <this> <gates|identity|plain|time|random|jltests> [argument …]
source "$(dirname "$0")/common.sh"; E=$H; O=$S/of-$A-${SLURM_JOB_ID:-0}-$1; mkdir -p $O/tjoin $E/logs/tjoin
for f in $E/../*; do n=$(basename $f); [ $n = tjoin ] || ln -sfn $(realpath $f) $O/$n; done
for f in $E/../tjoin/*; do n=$(basename $f); [ $n = logs ] || [ $n = common.sh ] || ln -sfn $(realpath $f) $O/tjoin/$n; done; ln -sfn $E/logs/tjoin $O/tjoin/logs
echo "source $E/common.sh; H=$O/tjoin" > $O/tjoin/common.sh; s=$1; shift; bash $O/tjoin/$s.sh "$@"; rm -rf $O
