#!/bin/bash
# which part of the stage a difference in the first check comes from: `next`, its library and ports on this stage's julia (nextlib), this stage with the ODE port before stage ode
# (oldode), this stage; by turns. ../kept/ask.jl, the store of checks filled by one run before. logs/parts.log      tools-local/onnode.sh -c 4 -m 30G -t 1:30:00 -- bash <this> [rounds]
D=$(cd "$(dirname "$0")" && pwd); L=$D/logs/parts.log; : > $L; export ENGINE=off STORE=1 DSET=parts; A="next nextlib oldode join"
quiet() { for k in $(seq 600); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; }
for i in $(seq 0 ${1:-8}); do for a in $([ $((i % 2)) = 0 ] && echo $A | tac -s' ' || echo $A); do ( export STAGE=$a; source $D/common.sh; mkdir -p $TMPDIR/parts; cp -n $W/whole-root/work/*.csv $TMPDIR/parts/; cd $TMPDIR/parts; [ $i = 0 ] && header >> $L; r=$($J --project=$WORK $I/kept/ask.jl 2>/dev/null < /dev/null | grep ' ms' | tr '\n' ' '); [ $i -lt 2 ] || echo "P $a $r" >> $L; quiet ); done; done
python3 -I - $L <<'P' | tee -a $L
import sys, re, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    if l.startswith('P '): d[l.split()[1]].append([float(x) for x in re.findall(r'([\d.]+) ms', l)])
for a, v in d.items(): print('S %-8s target %.0f ms, of it compiling %.0f; second %.0f ms, of it compiling %.0f; medians of %d' % (a, *(s.median(x[j] for x in v) for j in range(4)), len(v)))
P
