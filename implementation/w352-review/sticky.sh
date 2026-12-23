#!/bin/bash
# w352-review (E-719): sticky.jl; instructions by perf stat, alternating builds; the counters from the probe build. sticky.sh <rounds>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/sticky.log; echo "# sticky $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
j() { DEP=$R/wt/w352r-depot/$1; T=$2; shift 2; env JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib perf stat -x, -e instructions:u -o $DEP/ps.txt timeout -k 5 400 $R/$T/julia -t1 --startup-file=no $H/prog/sticky.jl "$@" 2>&1 | grep -E '^sticky: (plain|lib|fail)|failed|signal|Internal' | cut -c1-260; awk -F, '/instr/{printf "    %.3fG instructions\n", $1/1e9}' $DEP/ps.txt; }
for k in $(seq $1); do for h in plain lib fail; do for c in next:julia-next fix:wt/w352-julia; do IFS=: read n t <<< $c; echo "$n: $(j $n $t $h blocks | tr '\n' ' ')" >> $L; done; done; done
for h in lib fail; do for c in next:julia-next fix:wt/w352-julia r:wt/w352r-julia; do IFS=: read n t <<< $c; echo "$n: $(j $n $t $h tests | tr '\n' ' ')" >> $L; done; done
echo "r: $(j r wt/w352r-julia fail blocks | tr '\n' ' ')" >> $L
