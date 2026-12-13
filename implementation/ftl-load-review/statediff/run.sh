#!/bin/bash
# statediff on the library's load and the ODE port's, under the cut's masks (julia ftl-load).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> [julia tree] [masks]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; E=$W/experiments/implementation
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-load-julia}; J=$W/$T/julia; MASKS=${3:-0 5 15 2 8}
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-cmp-b3:$W/.julia-depot:
O=$H/../logs/statediff-$1; mkdir -p $O; L=$H/../logs/statediff-$1.txt
echo "# statediff $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $T $(git -C $W/$T rev-parse --short=10 HEAD) TraitWorld $(git -C $W/wt/ftl-tw rev-parse --short HEAD)" > $L
for e in "$W/wt/ftl-tw TraitWorld lib" "$E/w134/env_demo TraitDifferentialEquations ode"; do
  set -- $e
  nice -n 10 $J --startup-file=no --project=$1 -e "using $2" > /dev/null 2>&1
  for c in $MASKS; do FTL_CUT=$c nice -n 10 $J --startup-file=no --project=$1 $H/dump.jl $O/$3-$c.txt $2 >> $L 2>&1; done
  for c in $MASKS; do [ $c = 0 ] && continue; echo "## $3, mask $c against 0: $(nice $J --startup-file=no $H/compare.jl $O/$3-0.txt $O/$3-$c.txt)" >> $L; done
  nice $J --startup-file=no $H/compare.jl $O/$3-0.txt $O/$3-15.txt list > $O/$3-15-list.txt
done
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
