#!/bin/bash
# turns.sh [n]: a new session's first check of the target program and of a second one, base (580bb7066a) and stage by turns (../kept/ask.jl).   tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/turns.log; N=${1:-7}; : > $L; K=$(cd $H/../kept && pwd)
one() { ( export A=$1; source $H/common.sh; export JULIA=$JT/julia WORK DEPOT=${JULIA_DEPOT_PATH%:}; shift; bash $K/j.sh "$@" ); }
quiet() { ( export A=$1; source $H/common.sh; for k in $(seq 600); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done ); }
for a in base stage; do ( export A=$a; source $H/common.sh; header >> $L ); for i in 1 2; do one $a $K/ask.jl > /dev/null 2>&1 < /dev/null; quiet $a; done; done
for i in $(seq $N); do for a in $([ $((i % 2)) = 0 ] && echo stage base || echo base stage); do echo "$a $i $(one $a $K/ask.jl 2>/dev/null < /dev/null | grep ' ms' | tr '\n' ' ')" >> $L; quiet $a; done; done
python3 -I - $L <<'P' | tee -a $L
import sys, re, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    m = re.match(r'(base|stage) \d+ (.*)', l)
    if m: d[m[1]].append([float(x) for x in re.findall(r': ([\d.]+) ms', m[2])])
for a, v in d.items(): print('SUM', a, 'target %.0f ms, second %.0f ms; medians of %d' % (s.median(x[0] for x in v), s.median(x[1] for x in v), len(v)), [x[0] for x in v])
P
