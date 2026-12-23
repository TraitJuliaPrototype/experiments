#!/bin/bash
# ne9 (E-805): the cases of a file of this directory with ../ne9-review/harness.jl, with this stage's library and f09d0c3's.
#     [LIBS="ne9-tw ne8b-tw"] tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash wt/ne9-exp/implementation/ne9/second.sh <label> [names…]
HH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$HH/../../.." && pwd); label=$1; shift
export JT=${JT:-$W/w352c-julia} DB=${DB:-$W/ne9-depot/attack}
for l in ${LIBS:-ne9-tw ne8b-tw}; do ( export LIB=$W/$l; source $HH/../ne8b/common.sh; cd $HH
  { header; timeout 1500 $J --project=$LIB ../ne9-review/harness.jl ${CASES:-second}.jl "$@"; echo "exit $?"; } > logs/${CASES:-second}-$label-$l.log 2>&1 ) & done; wait
grep -H "WRONG\|false ref\|ERROR\|^total\|^exit" $HH/logs/${CASES:-second}-$label-*.log | sed 's#.*/##' | cut -c1-330
