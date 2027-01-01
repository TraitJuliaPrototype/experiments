#!/bin/bash
# The stage's gates and n336 on an arm, in the product setting and under `all`, side by side: logs/gates-<A>.log; the whole logs in /p/tmp.   A=<arm> tools-local/onnode.sh -c 16 -m 60G -t 0:30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; export J LIB H O=$S/gates-$A-$(git -C $JT rev-parse --short=10 HEAD); mkdir -p $O
one() { g=$1; f=${2:-}; P=$LIB; grep -q "^# project: TraitWorld" $g || P=$H/..; l=$O/$(basename $g .jl)${f:+-all}.log
  timeout -s KILL 300 $J $f --project=$P $g > $l 2>&1; e=$?; echo "$(basename $g .jl) ${f:-product}: exit $e, $(grep -v '^\s*@\|^ *\[\|^Stacktrace' $l | tail -1 | cut -c1-240)"; }
export -f one
{ header; for g in $H/../gates/n40[5-9]_*.jl $H/../gates/n336_*.jl; do echo "$g"; echo "$g --compile-by-facts=all"; done | xargs -P 8 -L 1 bash -c 'one "$@"' _ | sort; } > $H/logs/gates-$A.log; cat $H/logs/gates-$A.log
