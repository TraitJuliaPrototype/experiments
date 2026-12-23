#!/bin/bash
# ne9 (E-803): findings.jl with this stage's library and with f09d0c3's.
#     tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- bash wt/ne9-exp/implementation/ne9/findings.sh <label>
HH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$HH/../../.." && pwd); export JT=${JT:-$W/w352c-julia} DB=$W/ne9-depot/attack
for l in ne9-tw ne8b-tw; do ( export LIB=$W/$l; source $HH/../ne8b/common.sh; echo "== $l"; header; timeout 1000 $J --project=$LIB $HH/findings.jl 2>&1 ); done > $HH/logs/findings-$1.log
cut -c1-300 $HH/logs/findings-$1.log
