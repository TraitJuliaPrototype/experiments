#!/bin/bash
# t561 (E-934): load.jl on both trees, after precise.jl.    load.sh
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1
for t in ${TREES:-s475r-julia2 t561-julia}; do export JULIA_DEPOT_PATH=$R/wt/t561-depot/$t:$R/.julia-depot:; j="$R/wt/$t/julia -t1 --startup-file=no"
  echo "node $(hostname -s), $(date -Is), julia $t $(git -C $R/wt/$t rev-parse --short HEAD), TraitWorld $(git -C $R/wt/b5s1-tw rev-parse --short HEAD)"
  $j --project=$R/wt/b5s1-tw $H/precise.jl
  for p in TraitDifferentialEquations TraitTables; do $j --project=$R/$p $H/load.jl $p | cut -c1-300; done
done > $H/logs/load.log 2>&1; cat $H/logs/load.log
