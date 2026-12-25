#!/bin/bash
# what `using` the session's packages costs, `next` and this stage by turns: at a prompt (the session's first input) and in a script, with the store across sessions on and off; what is
# compiled meanwhile. The depots are those of the set `script` (sessions.sh). logs/using.log      tools-local/onnode.sh -c 4 -m 20G -t 40:00 -- bash <this> [rounds]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/using.log; : > $L; export ENGINE=off DSET=${DSET:-script}; U='using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics'
printf "#-- using\n$U\n#-- again\nBase.cumulative_compile_time_ns()\n" > /p/projects/coen/julia-trait-bound/wt/join-tmp/using-in.jl
for i in $(seq 0 ${1:-5}); do for a in $([ $((i % 2)) = 0 ] && echo next join || echo join next); do for s in 0 1; do ( export STAGE=$a STORE=$s; source $H/common.sh; [ $i$s = 00 ] && header >> $L; X=$TMPDIR/using-$a-$s; rm -f $X.trace
  python3 -I $I/sch/prompt.py --tsv $X.tsv $TMPDIR/using-in.jl -- $J --trace-compile=$X.trace --banner=no --history-file=no --project=$WORK > /dev/null 2>&1
  p=$(awk -F'\t' '/^using/{print $2 * 1000}' $X.tsv); c=$(grep -c precompile $X.trace); q=$($J --project=$WORK -e "Base.cumulative_compile_timing(true); t = time_ns(); $U; e = time_ns() - t; print(round(e / 1e6, digits = 1), ' ', round(Base.cumulative_compile_time_ns()[1] / 1e6, digits = 1))" 2>/dev/null)
  [ $i = 0 ] || echo "U $a store$s $p $c $q" >> $L ); done; done; done
python3 -I - $L <<'P' | tee -a $L
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    f = l.split()
    if f and f[0] == 'U' and len(f) == 7: d[f[2], f[1]].append([float(x) for x in f[3:]])
for k, v in sorted(d.items()): print('S', *k, 'at a prompt %.0f ms (%.0f compiled); in a script %.0f ms, of it compiling %.0f ms; medians of %d' % (*(s.median(x[j] for x in v) for j in range(4)), len(v)))
P
