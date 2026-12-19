#!/bin/bash
# Open issue 302: precompile pkg/PkgTT (a package image) on julia trees, each with a fresh depot, under a time limit
# (LIMIT s, default 150). Log: ../logs/i302-pkg-<label>.log.
#     tools-local/onnode.sh -c 2 -m 12G -t 0:20:00 -- bash <this> <label>:<julia tree> [...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
for lt in "$@"; do
  l=${lt%%:*}; T=$R/${lt#*:}
  L=$H/../logs/i302-pkg-$l.log
  D=$R/wt/c192-review-depot/pkg302-$l; rm -rf $D; mkdir -p $D
  echo "# $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${lt#*:} $(git -C $T log -1 --format=%h) limit ${LIMIT:-150} s" > $L
  s=$(date +%s)
  JULIA_DEPOT_PATH=$D: JULIA_LOAD_PATH="$H/pkg:@stdlib" nice -n 10 timeout -s KILL ${LIMIT:-150} $T/julia --startup-file=no -e '
    t = time(); using PkgTT; println("loaded after ", round(time() - t, digits = 1), " s; ", length(Base.specializations(only(methods(PkgTT.tt)))), " slots of tt")' >> $L 2>&1
  rc=$?
  pkill -KILL -f "$D" 2>/dev/null
  echo "exit $rc ($(( $(date +%s) - s )) s); image files: $(ls $D/compiled/*/ 2>/dev/null | grep PkgTT | tr '\n' ' ')" >> $L
  tail -n 2 $L
done
