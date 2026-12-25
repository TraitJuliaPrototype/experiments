#!/bin/bash
# ODECore's first solve in a fresh process, engine off (../ode/probes/first.jl): base and stage by turns, with the branches `ode` and without.   tools-local/onnode.sh -c 4 -m 20G -t 40:00 -- bash <this> [rounds]
H=$(cd "$(dirname "$0")" && pwd); n=${1:-9}; F=$H/logs/first.log; : > $F; PR=/p/projects/coen/julia-trait-bound/wt/ode-exp/implementation/ode/probes/first.jl
arm() { export A=${1%-*} P=${1#*-}; source $H/common.sh; }
ARMS="base-main base-ode stage-main stage-ode"
for a in $ARMS; do ( arm $a; header >> $F; $J --project=$WORK -e 'using TraitDifferentialEquations' > /dev/null 2>&1 ); done
for i in $(seq 1 $n); do for a in $([ $((i % 2)) = 0 ] && echo $ARMS | tac -s' ' || echo $ARMS); do ( arm $a; $J -t1 --project=$WORK $PR 2>/dev/null | sed "s/^F/$a $i/" >> $F ); done; done
python3 -I - $F <<'P' | tee -a $F
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    f = l.split()
    if len(f) == 4 and f[0].startswith(('base-', 'stage-')): d[f[0]].append((float(f[2]), float(f[3])))
for a, v in d.items(): print('S', a, 'the problem %.1f ms, the solve %.1f ms, both %.1f ms; medians of %d' % (s.median(x[0] for x in v), s.median(x[1] for x in v), s.median(x[0] + x[1] for x in v), len(v)))
P
