#!/bin/bash
# m424-review (E-822): this stage's gates and w352b's on one tree, side by side.   gates.sh <label>   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; o=$H/logs/gates-$1.log; header > $o; t=$(mktemp -d); export J R
$J -e 'using TraitWorld' >> $o 2>&1
one() { local s=$(date +%s) p="--project=$R/experiments/implementation"; grep -q '^# project: TraitWorld' $1 && p=""; timeout 900 $J $p $1 > $2 2>&1; local e=$?; if [ $e = 0 ]; then echo "PASS $(basename $1 .jl) $(( $(date +%s) - s )) s"; else echo "FAIL $(basename $1 .jl) exit $e"; tail -5 $2 | cut -c1-300 | sed 's/^/    /'; fi > $2.v; }
export -f one; W=$R/wt/w352b-exp/implementation/gates; M=$R/wt/m424-exp/implementation/gates
# n144 from the main checkout (experiments c55c192f): it keeps the environment, which a node that finds no user needs
[ -n "$2" ] && gs=$2
for g in ${gs:-$M/n18[0-3]*.jl $W/n14[2356]*.jl $R/experiments/implementation/gates/n144*.jl $W/n15[5-8]*.jl $W/n17[89]*.jl $W/n91*.jl $W/n9[02]*.jl $W/n98*.jl $H/../gates/n19[2-5]*.jl}; do [ -f $g ] && echo $g; done | xargs -P 8 -I{} bash -c 'one {} '$t'/$(basename {})'
cat $t/*.v >> $o; rm -rf $t; cat $o
