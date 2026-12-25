#!/bin/bash
# decl: this stage's gates (or those a pattern names) on this stage and on the base, side by side; logs/gates-<arm>.log
#     tools-local/onnode.sh -c 12 -m 60G -t 1:00:00 -- bash <this> [pattern]
D=$(cd "$(dirname "$0")" && pwd); W=$(cd $D/../../.. && pwd); export SETTING=${SETTING:-off}
for a in "decl-julia decl-tw" "chk4-julia sc2-tw"; do set -- $a "${@: -1}"; ( export JT=$W/$1 LIB=$W/$2; source $D/common.sh; $J --project=$LIB -e 'using TraitWorld' >/dev/null 2>&1; o=$D/logs/gates-$2.log; header > $o
  for g in $D/../gates/${PAT:-n2[89][0-9]_*.jl}; do case $(basename $g) in n28[0-7]*) continue;; esac; ( s=$(date +%s); $J --project=$LIB $g > $o.$(basename $g) 2>&1; e=$?; { echo "$(basename $g .jl): exit $e, $(( $(date +%s) - s )) s"; tail -4 $o.$(basename $g) | cut -c1-300; } >> $o; rm $o.$(basename $g) ) & done; wait; cat $o ) & done; wait
