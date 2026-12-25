#!/bin/bash
# decl, criterion 8: sizes, start-up, the library's load and precompilation, the base and this stage in turn; logs/cost.log.
#     tools-local/onnode.sh -c 4 -m 40G -t 2:00:00 -- bash <this> [runs of start-up and load] [precompilations]
D=$(cd "$(dirname "$0")" && pwd); W=$(cd $D/../../.. && pwd); n=${1:-15}; m=${2:-4}; o=$D/logs/cost.log; export SETTING=on JULIA_NUM_PRECOMPILE_TASKS=4
arm() { export JT=$W/$1-julia LIB=$W/$2 DB=$W/decl-depot; source $D/common.sh; P=$DB/cost-$1; export JULIA_DEPOT_PATH=$P:$R/.julia-depot:; mkdir -p $P; }
ms() { local s=$(date +%s%N); "$@" > /dev/null 2>&1; echo $(( ($(date +%s%N) - s) / 1000 )); }
{ for a in "chk4 sc2-tw" "decl decl-tw"; do arm $a; header; $J --project=$LIB -e 'using TraitWorld' 2>&1 | tail -2; stat -c 'SIZE %s %n' $JT/usr/lib/julia/sys.so $JT/usr/lib/julia/sys-*.so $(ls -t $P/compiled/v1.13/TraitWorld/*.so | head -1); done
  for i in $(seq $n); do for a in "chk4 sc2-tw" "decl decl-tw"; do arm $a
    echo "T ${a% *} start-up $(ms $J -e '')"; done
    for a in "chk4 sc2-tw" "decl decl-tw"; do arm $a; $J --project=$LIB -e 't = time_ns(); using TraitWorld; println("T ", ARGS[1], " load ", (time_ns() - t) ÷ 1000)' $a 2>/dev/null; done; done
  for i in $(seq $m); do for a in "chk4 sc2-tw" "decl decl-tw"; do arm $a; rm -rf $P/compiled/v1.13/TraitWorld; echo "T ${a% *} precompilation $(ms $J --project=$LIB -e 'using TraitWorld')"; done; done; } > $o 2>&1
python3 -I - $o <<'P' | tee -a $o
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    if l.startswith('T '):
        _, j, p, t = l.split(); d[p, j].append(int(t) / 1000)
for p in dict.fromkeys(q for q, _ in d):
    a, b = d[p, 'chk4'], d[p, 'decl']
    print(f"{p}: median {s.median(a):.1f} -> {s.median(b):.1f} ms ({100 * (s.median(b) / s.median(a) - 1):+.1f} %), least {min(a):.1f} -> {min(b):.1f} ({100 * (min(b) / min(a) - 1):+.1f} %), {len(a)} and {len(b)} runs")
P
grep SIZE $o
