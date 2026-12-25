#!/bin/bash
# The first solve (README): what is lost of the port's images and why (probes/ended.jl, probes/cell/cell.jl), and what the solve compiles (probes/first.jl). Engine off.
# Arms: base, stage, and cell: the stage's port with one constructor of TraitArrayTools written with two more arguments (wt/ode-cell-root), which tells
# the cause's share; it is a measurement's copy, no proposal. Logs: ended-<arm>.log, first-<arm>.log (the compile times by method), first-times.log, cell.log (the smallest case, and the methods the lookup drops), every-<arm>.log
#     tools-local/onnode.sh -c 4 -m 20G -t 40:00 -- bash <this> [rounds]      (LAST=1: the last two alone)
H=$(cd "$(dirname "$0")" && pwd); n=${1:-9}; F=$H/logs/first-times.log; [ -n "${LAST:-}" ] || : > $F
arm() { export ARM=$1 ENGINE=off; [ $1 = cell ] && export XROOT=/p/projects/coen/julia-trait-bound/wt/ode-cell-root; source $H/common.sh; }
[ -n "${LAST:-}" ] || for a in base stage cell; do ( arm $a; header > $H/logs/ended-$a.log; header > $H/logs/first-$a.log; header >> $F
  $J --project=$WORK -e 'using TraitDifferentialEquations' > /dev/null 2>&1
  $J -t1 --project=$WORK $H/probes/ended.jl >> $H/logs/ended-$a.log 2>&1
  $J -t1 --project=$WORK --trace-compile=stderr --trace-compile-timing $H/probes/first.jl 2>&1 | sed -n '/^BEGIN/,$p' >> $H/logs/first-$a.log ); done
[ -n "${LAST:-}" ] || for i in $(seq 1 $n); do for a in $([ $((i % 2)) = 0 ] && echo cell stage base || echo base stage cell); do ( arm $a; $J -t1 --project=$WORK $H/probes/first.jl 2>/dev/null | sed "s/^F/$a $i/" >> $F ); done; done
[ -n "${LAST:-}" ] || python3 -I - $F <<'P' | tee -a $F
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    f = l.split()
    if len(f) == 4 and f[0] in ('base', 'stage', 'cell'): d[f[0]].append((float(f[2]), float(f[3])))
for a, v in d.items(): print('S', a, 'the problem %.1f ms, the solve %.1f ms, both %.1f ms; medians of %d' % (s.median(x[0] for x in v), s.median(x[1] for x in v), s.median(x[0] + x[1] for x in v), len(v)))
P
( arm stage; o=$H/logs/cell.log; header > $o; for w in struct nostruct; do rm -rf $W/ode-tmp/cell/$w; $J --project=$LIB $H/probes/cell/cell.jl $W/ode-tmp/cell $w >> $o 2>&1; done
  $J -t1 --project=$WORK $H/probes/dropped.jl >> $o 2>&1 ); cat $H/logs/cell.log
for a in base stage; do ( arm $a; o=$H/logs/every-$a.log; header > $o; $J -t1 --project=$WORK $H/probes/every.jl 2>&1 | grep "^EVERY\|^   \|ERROR" >> $o; cat $o ); done
