#!/bin/bash
# ops: load times before and after, interleaved: loadtime.sh <runs> <package…>; julia's start is the line `(start)`.   onnode.sh -c 4 -m 30G -t 2:00:00 -- bash <this> 15 TraitWorld TraitTables …
export SETTING=${SETTING:-off}; n=$1; shift; H0=$(cd "$(dirname "$0")" && pwd); source $H0/common.sh; o=$LOGS/loadtime-${LABEL:-all}.log
arm() { export JT=$R/wt/$1 LIB=$R/wt/$2; source $H0/common.sh; E=$R/wt/ops-work/env-load-$1-$2; [ -f $E/Project.toml ] || python3 $H/mkenv.py $E $LIB ft6/env_demo; }
export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}; A=("ftb-julia2 chk1-snap" "ops-julia2 ops-tw")
{ for a in "${A[@]}"; do arm $a; header; for p in "$@"; do $J --project=$E -e "import $p" 2>&1 | tail -3; done; ls -l $JT/usr/lib/julia/*.so | awk '{print $5, $9}'; done
  for i in $(seq $n); do for a in "${A[@]}"; do arm $a
    s=$(date +%s%N); $J -e ''; echo "T $(basename $JT) (start) $(( ($(date +%s%N) - s) / 1000 ))"
    for p in "$@"; do $J --project=$E -e "t = time_ns(); import $p; println(\"T $(basename $JT) $p \", (time_ns() - t) ÷ 1000)" 2>/dev/null; done; done; done; } > $o 2>&1
python3 -I - $o <<'P' | tee -a $o
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    if l.startswith('T '): _, j, p, t = l.split(); d[p, j].append(int(t) / 1000)
for p in dict.fromkeys(k[0] for k in d):
    a, b = d[p, 'ftb-julia2'], d[p, 'ops-julia2']
    print(f"{p}: median {s.median(a):.1f} -> {s.median(b):.1f} ms ({100 * (s.median(b) / s.median(a) - 1):+.1f} %), least {min(a):.1f} -> {min(b):.1f} ms ({100 * (min(b) / min(a) - 1):+.1f} %), {len(a)} and {len(b)} runs")
P
