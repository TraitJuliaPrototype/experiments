#!/bin/bash
# m368 (E-828): what the walk of finding 495 costs where a set joins a set: the instructions of a process that loads each
# trait package from its image, and of two demonstrators' sessions, on the merge without the walk (87b8d30fa7) and with it (36e188a0a2).
#     tools-local/onnode.sh -c 16 -m 48G -t 0:40:00 -- bash <this> <name=julia tree>...     one job, the trees side by side
R=$TW_ROOT; H=$R/wt/m368-exp/implementation/m368; A=$R/experiments/implementation/w135/apps
one() {
  local n=${1%%=*} t=$R/${1#*=} L=$H/logs/load495-${1%%=*}.log D; D=$(mktemp -d)
  export JULIA_DEPOT_PATH=$R/wt/m368-depot-l-$n:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1; mkdir -p $R/wt/m368-depot-l-$n
  echo "# load495 $(date -Is) $(hostname) $n $(git -C $t log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h); perf stat -r 5, one thread; load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
  awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > $D/t.csv
  st() { local what=$1; shift; "$@" > $D/out 2>&1 || { echo "$what FAILED: $(tail -2 $D/out | tr '\n' ' ')" >> $L; return; }
    perf stat -r 5 -x, -e instructions:u -o $D/ps "$@" > /dev/null 2>&1; echo "$what $(grep instr $D/ps | awk -F, '{printf "%.3f G instructions (+- %s)", $1/1e9, $4}')" >> $L; }
  for p in TraitWorld TraitTables TraitMakie TraitDifferentialEquations; do
    st "using $p" $t/julia -t1 --startup-file=no --project=$R/$p -e "using $p"
  done
  st "app table" $t/julia -t1 --startup-file=no --project=$R/experiments/implementation/w156/env_demo -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $A/table.jl $D/t.csv
  st "app ode" $t/julia -t1 --startup-file=no --project=$R/experiments/implementation/w156/env_demo -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $A/ode.jl
  rm -rf $D; echo done >> $L
}
for c in "$@"; do one "$c" & done; wait
