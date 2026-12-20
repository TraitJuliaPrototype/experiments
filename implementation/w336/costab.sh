#!/bin/bash
# w336 (E-689): prog/dispatchcost.jl with the library, `next` and the fix alternating process by process (A B A B …), so
# that the machine's load falls on both alike: K rounds per shape, N first calls each.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this> <label> <julia tree A> <julia tree B> <library tree> [K] [N]
# logs/costab-<label>.log (grep `dispatchcost:`; each line prefixed by its tree)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; A=$2; B=$3; LIB=$R/$4; K=${5:-7}; N=${6:-4000}
L=$H/logs/costab-$label.log
v() { $R/$1/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null; }
echo "# costab $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | A $A $(v $A), B $B $(v $B), library ${LIB#$R/} $(git -C $LIB log -1 --format=%h); K=$K N=$N" > $L
for t in $A $B; do
  JULIA_DEPOT_PATH=$R/wt/w336-depot/costab-$(basename $t):$R/.julia-depot: JULIA_PKG_OFFLINE=true nice -n 10 $R/$t/julia --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
done
for shape in flat nested; do
  for k in $(seq $K); do
    for t in $A $B; do
      echo "$t: $(JULIA_DEPOT_PATH=$R/wt/w336-depot/costab-$(basename $t):$R/.julia-depot: JULIA_PKG_OFFLINE=true timeout 300 nice -n 10 $R/$t/julia --startup-file=no --project=$LIB $H/prog/dispatchcost.jl with $shape $N 2>&1 | tail -1)" >> $L
    done
  done
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
