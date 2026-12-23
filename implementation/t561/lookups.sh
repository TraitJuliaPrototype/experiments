#!/bin/bash
# t561: lookups.jl for the three packages on both trees.    lookups.sh
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1
for t in ${TREES:-s475r-julia2 t561-julia}; do export JULIA_DEPOT_PATH=$R/wt/t561-depot/$t:$R/.julia-depot:
  echo "node $(hostname -s), $(date -Is), julia $t $(git -C $R/wt/$t rev-parse --short HEAD)$(git -C $R/wt/$t diff --quiet || echo '+dirty')"
  for p in TraitDifferentialEquations TraitMakie TraitTables; do $R/wt/$t/julia -t1 --startup-file=no --project=$R/$p $H/lookups.jl $p $LIST; done
done > $H/logs/lookups.log 2>&1; cat $H/logs/lookups.log
