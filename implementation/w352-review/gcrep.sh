#!/bin/bash
# w352-review (E-713): gcblocks.jl, K processes per way and build.  gcrep.sh <K> <N> <way> ...
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; K=$1; N=$2; shift 2; L=$H/logs/gcrep${SUFFIX:-}.log
echo "# gcrep $(date -Is) $(hostname) K=$K N=$N" > $L
for w in "$@"; do for lt in ${BUILDS:-next:julia-next fix:wt/w352-julia}; do l=${lt%%:*}; t=${lt#*:}
  DEP=$R/wt/w352r-depot/$l; V="JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib"
  for k in $(seq $K); do echo "$V ${EXTRA:-} timeout -k 5 300 $R/$t/julia --startup-file=no $H/prog/gcblocks.jl $w $N 2>&1 | grep -E '^gcblocks|signal|ERROR|rror' | head -4 | sed 's/^/$l $k: /' | cut -c1-260"; done
done; done | xargs -P ${PAR:-8} -d '\n' -n 1 bash -c >> $L
sort -o $L $L
