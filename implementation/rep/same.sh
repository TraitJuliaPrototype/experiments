#!/bin/bash
# rep: every report of comp's program in full, by order, and between two libraries.   tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash <this> <label> [library…]
l=$1; shift; RH=$(cd "$(dirname "$0")" && pwd)
for L in "${@:-chk2-tw rep-tw}"; do for x in $L; do ( export LIB=$x; source $RH/common.sh; python3 $H/setup.py $WORK $LIB; arm typed; header; $J --project=$PROJ $RH/same.jl $TMPDIR/same-$x.txt 2>&1 ); done; done > $RH/logs/same-$l.log
cd ${REPTMP:-$RH/../../../rep-tmp}; set -- ${@:-chk2-tw rep-tw}; [ $# -ge 2 ] && { diff same-$1.txt same-$2.txt > $RH/logs/same-$l.diff && echo "the two libraries' reports are equal" || echo "they differ: $(grep -c '^[<>]' $RH/logs/same-$l.diff) lines"; } | tee -a $RH/logs/same-$l.log
cut -c1-500 $RH/logs/same-$l.log
