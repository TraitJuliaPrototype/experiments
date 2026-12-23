#!/bin/bash
# ne9 (E-803): attack.jl with this stage's library and, for the difference, f09d0c3's.
#     tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash wt/ne9-exp/implementation/ne9/attack.sh <label> [names…]
HH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$HH/../../.." && pwd); label=$1; shift
export JT=${JT:-$W/w352c-julia} DB=${DB:-$W/ne9-depot/attack}
for l in ${LIBS:-ne9-tw ne8b-tw}; do ( export LIB=$W/$l; source $HH/../ne8b/common.sh
  { header; timeout 1500 $J --project=$LIB $HH/attack.jl "$@"; echo "exit $?"; } > $HH/logs/attack-$label-$l.log 2>&1 ) & done; wait
grep -H "^attack\|^exit\|WRONG\|not as" $HH/logs/attack-$label-*.log | sed 's#.*/##' | cut -c1-240
