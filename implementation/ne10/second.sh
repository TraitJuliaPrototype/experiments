#!/bin/bash
# ne10 (E-900): the cases of a file of ../ne9 (DIR=ne9-review: that one's) with ../ne9-review/harness.jl, with this stage's library and, LIBS="ne10-base", e5e2a9a's.
#     [LIBS="ne10-tw"] tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash wt/ne10-exp/implementation/ne10/second.sh <label> [names…]
HH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$HH/../../.." && pwd); label=$1; shift
export JT=${JT:-$W/m391r-julia} DB=${DB:-$W/ne10-depot/attack}
for l in ${LIBS:-ne10-tw}; do ( export LIB=$W/$l; source $HH/../ne8b/common.sh; cd $HH/../${DIR:-ne9}
  { header; timeout 1500 $J --project=$LIB ../ne9-review/harness.jl ${CASES:-second}.jl "$@"; echo "exit $?"; } > $HH/logs/${CASES:-second}-$label-$l.log 2>&1 ) & done; wait
grep -H "WRONG\|false ref\|ERROR\|^total\|^exit" $HH/logs/${CASES:-second}-$label-*.log | sed 's#.*/##' | cut -c1-330
