#!/bin/bash
# ne9-review: a file of cases with each library, side by side; logs/<cases>-<label>-<lib>.log
#     [JT=…] [LIBS="ne9-tw ne8b-tw"] tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash wt/ne9r-exp/implementation/ne9-review/run.sh <cases> <label> [names…]
RH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$RH/../../.." && pwd); f=$1 label=$2; shift 2
for l in ${LIBS:-ne9-tw ne8b-tw}; do ( export LIB=$W/$l; source $RH/common.sh; cd $RH
  { header; timeout 1500 $J --project=$LIB harness.jl $f.jl "$@"; echo "exit $?"; } > logs/$f-$label-$l.log 2>&1 ) & done; wait
grep -H "WRONG\|false ref\|ERROR\|^total\|^exit" $RH/logs/$f-$label-*.log | sed 's#.*/##' | cut -c1-330
