#!/bin/bash
# FT-A1 (E-594): the heads and the stage in one job, alternating, for a same-node control: julia `next` with the
# workspace's library, port, forks and ndport (E-588's environments), and the stage's switch with its environments.
# Two runs each, after a warm-up of every environment; E-588's form (one thread, w145/loads/load.jl).
#     tools-local/onnode.sh -c 4 -t 2:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=/p/projects/coen/julia-trait-bound; label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
I=$W/experiments/implementation; CSV=$W/experiments/interfaces/App/data/sample.csv
L=$H/logs/times2-$label.txt
echo "# E-594 heads and stage $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | heads: julia-next $(git -C $W/julia-next log -1 --format=%h) TraitWorld $(git -C $W/TraitWorld log -1 --format=%h); stage: wt/fta1-julia $(git -C $W/wt/fta1-julia log -1 --format=%h) TraitWorld $(git -C $W/wt/fta1-tw log -1 --format=%h); product, strict off, -t 1" > $L
run() { # tag julia depot lib env-lib env-demo env-forks env-nd
  local tag=$1 J=$2 D=$3 LIB=$4 EL=$5 ED=$6 EF=$7 EN=$8
  jl() { JULIA_DEPOT_PATH=$D:$W/.julia-depot: nice -n 10 $J -t 1 --startup-file=no "$@"; }
  echo "## $tag, load $(cut -d' ' -f1 /proc/loadavg)" >> $L
  echo "Dates alone: $(jl -e 'print(round(1e3 * @elapsed(@eval using Dates); digits = 1), " ms")' 2>&1 | tail -1)" >> $L
  jl --project=$LIB $I/w145/loads/load.jl walk TraitWorld 2>&1 | grep '^LOAD' | cut -d'|' -f1-3 >> $L
  echo "late: $(jl --project=$EL $I/w134/plain.jl $CSV late 2>&1 | grep -E '^using TraitWorld' | tr '\n' ' ')" >> $L
  jl --project=$ED $I/w145/loads/load.jl walk TraitDifferentialEquations 2>&1 | grep '^LOAD' | cut -d'|' -f1-3 >> $L
  jl --project=$EF $I/w145/loads/load.jl walk CSV DataFrames 2>&1 | grep '^LOAD' | cut -d'|' -f1-3 >> $L
  jl --project=$EN $I/w145/loads/load.jl walk NetworkDynamics 2>&1 | grep '^LOAD' | cut -d'|' -f1-3 >> $L
}
HEADS="$W/julia-next/julia $W/wt/fta1-depot-heads $W/TraitWorld $I/w134/env_lib $I/w134/env_demo $I/w134/env_forks $W/ndport/env_unified"
STAGE="$W/wt/fta1-julia/julia $W/wt/fta1-depot $W/wt/fta1-tw $H/env-lib $H/env-demo $H/env-forks $H/env-nd"
for s in "$HEADS" "$STAGE"; do set -- $s
  for p in "$3 TraitWorld" "$4 CSV,DataFrames,TraitWorld" "$5 TraitDifferentialEquations" "$6 CSV,DataFrames" "$7 NetworkDynamics"; do
    set -- $s; e=($p); JULIA_DEPOT_PATH=$2:$W/.julia-depot: nice -n 10 $1 -t 1 --startup-file=no --project=${e[0]} -e "using ${e[1]}" > /dev/null 2>&1
    JULIA_DEPOT_PATH=$2:$W/.julia-depot: nice -n 10 $1 -t 1 --startup-file=no --project=${e[0]} -e "using ${e[1]}" > /dev/null 2>&1
  done
done
for r in 1 2; do run "heads run $r" $HEADS; run "stage (switch) run $r" $STAGE; done
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
