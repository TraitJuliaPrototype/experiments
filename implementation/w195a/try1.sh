#!/bin/bash
# W-195a: the record oracle's discriminating probe on both trees (a first try of record.sh)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/w195a-exp/tools/oracles; O=$R/wt/w195a-exp/implementation/w195a/runs
source $R/env.sh > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true TW_ROOT=$R
for t in julia-next:next wt/f294-julia-b:f294b; do
  tree=${t%%:*}; l=${t##*:}
  JULIA_DEPOT_PATH=$R/wt/w195a-depot-$l:$R/.julia-depot: bash $H/record.sh $tree $O/try1-$l "$@"
  echo "== $l"; cat $O/try1-$l/record.txt $O/try1-$l/record.counts; head -20 $O/try1-$l/record.fails
done
