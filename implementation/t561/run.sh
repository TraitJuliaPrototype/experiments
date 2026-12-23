#!/bin/bash
# t561: a program's rows, a process each.    [TREE=wt/<tree>] [LIB=wt/<library>] run.sh <program> <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
JT=$R/${TREE:-wt/t561-julia}; LIB=$R/${LIB:-wt/t527-tw}; export JULIA_DEPOT_PATH=$R/wt/t561-depot:$R/.julia-depot:
mkdir -p $R/wt/t561-depot $H/logs; export J="$JT/julia --startup-file=no --project=$LIB" P="${TRIAL:+$H/trial.jl }$([ -n "$TRIAL" ] && echo $1.jl || echo $H/$1.jl)"; o=$H/logs/$1-$2.log
echo "node $(hostname -s), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), TraitWorld $(git -C $LIB rev-parse --short HEAD)" > $o
$J -e 'using TraitWorld' >> $o 2>&1
n=$($J $P count); t=$(mktemp -d -p $R/wt/t561-depot)
export t; seq 1 $n | xargs -P ${PAR:-12} -I{} bash -c 'timeout -k 5 300 $J $P {} > $t/{} 2> $t/{}.err; r=$?; [ $r = 0 ] || echo " WRONG exit $r: $(grep -aEm1 "Unreachable|signal|ERROR|Error" $t/{}.err | cut -c1-200)" >> $t/{}'
for i in $(seq 1 $n); do head -c 600 $t/$i; done >> $o
echo "wrong $(grep -ac WRONG $o) of $n, not asked $(grep -ac 'not asked' $o)" >> $o; cut -c1-230 $o
