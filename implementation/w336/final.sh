#!/bin/bash
# w336: every probe of the stage on one build of the fix, one after another in one job (the label `fix`): the probe
# table (session.sh), extras.sh, the trimmed builds (builds.sh), the gates (gates.sh), the costs (cost.sh: the dispatch
# case interleaved with `next`'s, two rounds, then the load).
#     tools-local/onnode.sh -c 4 -m 24G -t 2:00:00 -- bash <this> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd)
T=$1; LIB=$2
bash $H/session.sh fix $T $LIB > /dev/null 2>&1
bash $H/extras.sh fix $T $LIB > /dev/null 2>&1
bash $H/extras.sh next julia-next $LIB > /dev/null 2>&1
bash $H/builds.sh fix $T $LIB > /dev/null 2>&1
bash $H/gates.sh fix $T $LIB > /dev/null 2>&1
for k in 1 2; do
  bash $H/cost.sh next-$k julia-next $LIB dispatch > /dev/null 2>&1
  bash $H/cost.sh fix-$k $T $LIB dispatch > /dev/null 2>&1
done
bash $H/cost.sh fix $T $LIB load > /dev/null 2>&1
echo "final: done $(date -Is)"
