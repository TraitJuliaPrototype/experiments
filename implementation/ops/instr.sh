# instructions and page faults of julia's start and of the library's load, before and after, on this node; the arms' order alternates
R=/p/projects/coen/julia-trait-bound; export SETTING=off; source $R/wt/ops-exp/implementation/ops/common.sh; o=$R/wt/ops-exp/implementation/ops/logs/loadtime-perf.log
which perf; T=$(mktemp -d); 
run() { export JT=$R/wt/$1 LIB=$R/wt/$2; source $R/wt/ops-exp/implementation/ops/common.sh; E=$R/wt/ops-work/env-load-$1-$2
  for w in start lib; do c=''; [ $w = lib ] && c='import TraitWorld'; s=$(date +%s%N); if command -v perf >/dev/null; then perf stat -x, -e instructions:u,page-faults,task-clock -o $T/p $J --project=$E -e "$c" ; else $J --project=$E -e "$c"; : > $T/p; fi; t=$((($(date +%s%N)-s)/1000))
  echo "P $1 $w $t $(grep -v '^#' $T/p | cut -d, -f1 | tr '\n' ' ')"; done; }
{ header; for i in $(seq 20); do if ((i%2)); then run ord-julia ops-unified; run ops-julia2 ops-tw; else run ops-julia2 ops-tw; run ord-julia ops-unified; fi; done; } > $o 2>&1
python3 -I - $o <<'P' | tee -a $o
import sys,collections,statistics as s
d=collections.defaultdict(list)
for l in open(sys.argv[1]):
    if l.startswith('P '):
        x=l.split(); d[x[2],x[1]].append([float(v) for v in x[3:] if v.replace('.','').isdigit()])
for k,v in sorted(d.items()): print(*k, 'wall us, instructions, faults, task-clock ms: medians', *[f"{s.median(c):.1f}" for c in zip(*v)], 'least', *[f"{min(c):.1f}" for c in zip(*v)], len(v))
P
