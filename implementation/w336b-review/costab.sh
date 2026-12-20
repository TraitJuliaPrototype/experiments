#!/bin/bash
# w336b-review (E-705): prog/invariant.jl's `cost` way on two julia trees alternating process by process on one node,
# K rounds: dispatch at a set's method that Julia would cache wider (a `@nospecialize` argument, a vararg) at 4,000 types
# never seen, against the same with no set; a failed member's call in a loop.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <tree A> <tree B> <library tree> [K]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; A=$2; B=$3; LIB=$R/$4; K=${5:-5}; L=$H/logs/costab-$label.log
v() { $R/$1/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null; }
echo "# costab $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | A $A $(v $A), B $B $(v $B), library ${LIB#$R/} $(git -C $LIB log -1 --format=%h); K=$K" > $L
for k in $(seq $K); do
  for t in $A $B; do
    lab=fix; [ $t = $B ] && lab=base
    echo "$t: $(JULIA_DEPOT_PATH=$R/wt/w336br-depot/session-$lab:$R/.julia-depot: JULIA_PKG_OFFLINE=true timeout 300 nice -n 10 $R/$t/julia --startup-file=no --project=$LIB $H/prog/invariant.jl cost 2>&1 | grep '^invariant: cost' | cut -c18-)" >> $L
  done
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
