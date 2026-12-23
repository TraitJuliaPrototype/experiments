#!/bin/bash
# ne10 (E-900): attack.jl with this stage's library and LIBS="ne10-base", e5e2a9a's.
#     tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash wt/ne10-exp/implementation/ne10/attack.sh <label> [names…]
HH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$HH/../../.." && pwd); label=$1; shift
export JT=${JT:-$W/m391r-julia} DB=${DB:-$W/ne10-depot/attack}
for l in ${LIBS:-ne10-tw}; do ( export LIB=$W/$l; source $HH/../ne8b/common.sh
  { header; timeout 1500 $J --project=$LIB $HH/../ne9/attack.jl "$@"; echo "exit $?"; } > $HH/logs/attack-$label-$l.log 2>&1 ) & done; wait
grep -H "^attack\|^exit\|WRONG\|not as" $HH/logs/attack-$label-*.log | sed 's#.*/##' | cut -c1-240
