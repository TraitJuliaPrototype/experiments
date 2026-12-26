#!/bin/bash
# ODECore's first solve in a fresh process, engine off (../ode/probes/first.jl), `next` and this stage by turns.   tools-local/onnode.sh -c 4 -m 20G -t 40:00 -- bash <this> [rounds]
# (`next` has the port before stage `ode`: the solve of a smaller core. The branches `ode` on `next`'s julia: ../drops/logs/first.log, 21.7 ms)
H=$(cd "$(dirname "$0")" && pwd); n=${1:-9}; F=$H/logs/solve.log; : > $F; export ENGINE=off DSET=solve
for a in next edge; do ( export STAGE=$a; source $H/common.sh; header >> $F; $J --project=$WORK -e 'using TraitDifferentialEquations' > /dev/null 2>&1 ); done
for i in $(seq 1 $n); do for a in $([ $((i % 2)) = 0 ] && echo edge next || echo next edge); do ( export STAGE=$a; source $H/common.sh; $J -t1 --project=$WORK $I/ode/probes/first.jl 2>/dev/null | sed "s/^F/$a $i/" >> $F ); done; done
python3 -I - $F <<'P' | tee -a $F
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    f = l.split()
    if len(f) == 4 and f[0] in ('next', 'edge'): d[f[0]].append((float(f[2]), float(f[3])))
for a, v in d.items(): print('S', a, 'the problem %.1f ms, the solve %.1f ms, both %.1f ms; medians of %d' % (s.median(x[0] for x in v), s.median(x[1] for x in v), s.median(x[0] + x[1] for x in v), len(v)))
P
