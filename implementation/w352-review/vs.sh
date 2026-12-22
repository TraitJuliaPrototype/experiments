#!/bin/bash
# w352-review (E-719): vs.jl on `next` and the fix, alternating processes on one node and one core; user instructions and
# cycles by perf stat; then a profile of each by perf record.  vs.sh <rounds>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/vs.log; echo "# vs $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) paranoid $(cat /proc/sys/kernel/perf_event_paranoid)" > $L
e() { DEP=$R/wt/w352r-depot/$1; export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib; }
for k in $(seq $1); do for c in next:julia-next fix:wt/w352-julia; do IFS=: read n t <<< $c; e $n
  perf stat -x, -e instructions:u,cycles:u -o $DEP/ps.txt $R/$t/julia -t1 --startup-file=no $H/prog/vs.jl 42 > $DEP/vs.out 2>&1
  echo "$n: $(grep '^vs' $DEP/vs.out) $(grep -E 'instr|cycles' $DEP/ps.txt | awk -F, '{printf "%s %.2fG ", $3, $1/1e9}')" >> $L; done; done
for c in next:julia-next fix:wt/w352-julia; do IFS=: read n t <<< $c; e $n
  perf record -F 2000 -g -e cycles:u -o $DEP/perf.data $R/$t/julia -t1 --startup-file=no $H/prog/vs.jl 102 > /dev/null 2>&1
  echo "== $n self" >> $L; perf report -i $DEP/perf.data --no-children -g none --stdio 2>/dev/null | grep -vE '^#|^$' | head -28 | cut -c1-120 >> $L; rm -f $DEP/perf.data; done
