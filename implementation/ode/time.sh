#!/bin/bash
# Criterion 2: the solver's hot cases, the load and the first solve, stage and base by turns, engine off: logs/time.log, then its summary.
#     tools-local/onnode.sh -c 2 -m 20G -t 1:30:00 -- bash <this> [rounds]
D=$(cd "$(dirname "$0")" && pwd); export ENGINE=off; n=${1:-7}; o=$D/logs/time.log; : > $o
for i in $(seq 0 $n); do for a in $([ $((i % 2)) = 0 ] && echo base stage || echo stage base); do ( export ARM=$a; source $D/common.sh; [ $i = 0 ] && { header >> $o; $J --project=$WORK -e 'using TraitDifferentialEquations' > /dev/null 2>&1; exit; }
  $J -t1 --project=$WORK $AH/time.jl 2>&1 | grep "^[TC] \|ERROR" | sed "s/^/$a $i /" >> $o ); done; done
python3 -I - $o <<'P' | tee -a $o
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    f = l.split()
    if len(f) > 3 and f[2] == 'T': d[f[3], 'time', f[0]].append(float(f[4]))
    if len(f) > 3 and f[2] == 'C':
        for k, x in zip(('least', 'median', 'bytes'), f[4:7]): d[f[3], k, f[0]].append(float(x))
for c, k in dict.fromkeys((c, k) for c, k, _ in d):
    a, b = d[c, k, 'base'], d[c, k, 'stage']
    print(f"S {c} {k}: base {s.median(a):.1f}, stage {s.median(b):.1f} ({100 * (s.median(b) / s.median(a) - 1):+.1f} %); least {min(a):.1f}, {min(b):.1f} ({100 * (min(b) / min(a) - 1):+.1f} %); {len(a)} and {len(b)} runs")
P
