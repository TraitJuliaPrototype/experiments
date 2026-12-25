#!/bin/bash
# load, first table, first histogram (probes/firsts.jl), and the precompilation of the three packages, the base and the stage by turns; logs/cost-<engine>.log
#     [ENGINE=on] tools-local/onnode.sh -c 4 -m 30G -t 2:00:00 -- bash <this> [rounds] [precompilations]
D=$(cd "$(dirname "$0")" && pwd); n=${1:-15}; m=${2:-4}; export ENGINE=${ENGINE:-off}; o=$D/logs/cost-$ENGINE.log; Y=$D/../../../whole-tmp
arm() { export STAGE=$1; source $D/common.sh; }
prec='for p in ("TraitTables", "TraitCSV", "TraitMakie"); id = Base.identify_package(p); t = time_ns(); Base.compilecache(id, devnull, devnull); println("P ", ENV["ARM"], " ", p, " ", (time_ns() - t) / 1e6); end'
{ for a in base stage; do arm $a; header; (cd $WORK; $J --project=. -e 'using TraitTables, TraitCSV, TraitMakie' 2>&1 | tail -1 | cut -c1-200); done
  for i in $(seq $m); do for a in base stage; do arm $a; for p in TraitMakie TraitCSV TraitTables; do rm -rf $W/whole-depot/$ARM/compiled/v1.13/$p; done; $J --project=$WORK -e "$prec" 2>&1 | grep '^P'; done; done
  for i in $(seq 0 $n); do for a in base stage; do arm $a; x=$($J --project=$WORK $D/probes/firsts.jl $WORK/visit1.csv 2>&1 | grep '^T '); [ $i = 0 ] || echo "$x"; done; done
  for a in base stage; do arm $a; for p in TraitTables TraitCSV TraitMakie; do echo "SIZE $ARM $p $(ls -t $W/whole-depot/$ARM/compiled/v1.13/$p/*.so | head -1 | xargs stat -c %s)"; done; done; rm -f $TMPDIR/h*.png; } > $o 2>&1
python3 -I - $o <<'P' | tee -a $o
import sys, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    w = l.split()
    if l.startswith('T '):
        for k, v in zip(w[2::2], w[3::2]): d[k, w[1].split('-')[0]].append(float(v))
    if l.startswith('P '): d['precompile ' + w[2], w[1].split('-')[0]].append(float(w[3]))
    if l.startswith('SIZE'): d['image ' + w[2], w[1].split('-')[0]].append(int(w[3]) / 1e3)
for p in dict.fromkeys(q for q, _ in d):
    a, b = d[p, 'base'], d[p, 'stage']
    print(f"{p}: median {s.median(a):.1f} -> {s.median(b):.1f} ({100 * (s.median(b) / s.median(a) - 1):+.1f} %), least {min(a):.1f} -> {min(b):.1f} ({100 * (min(b) / min(a) - 1):+.1f} %), {len(a)} and {len(b)} runs")
P
