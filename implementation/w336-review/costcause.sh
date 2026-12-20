#!/bin/bash
# w336-review (E-695): open issue 343's cause. prog/dispatchcost.jl (the stage's, with a third shape `nofree`: a Ref
# where `nested` has a Vector, no membership below the top), with the library, `next` and the fix alternating process
# by process, K rounds per shape, N first calls each. Where the fix's cost is the lookup at a miss whose types hold a
# member below their top, `nofree` costs the same on both builds and `nested` does not.
#     [WITH=without] [SHAPES="flat nested"] tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this> <label> <julia tree A> <julia tree B> <library tree> [K] [N]
# WITH=without: no trait package loaded, so no hook and none of the fix runs: the control for a difference of the builds themselves.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; A=$2; B=$3; LIB=$R/$4; K=${5:-5}; N=${6:-4000}; WITH=${WITH:-with}; SHAPES=${SHAPES:-nested nofree flat}
L=$H/logs/costcause-$label.log; mkdir -p $H/logs
v() { $R/$1/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null; }
echo "# costcause $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | A $A $(v $A), B $B $(v $B), library ${LIB#$R/} $(git -C $LIB log -1 --format=%h); K=$K N=$N" > $L
for t in $A $B; do
  JULIA_DEPOT_PATH=$R/wt/w336r-depot/cost-$(basename $t):$R/.julia-depot: JULIA_PKG_OFFLINE=true nice -n 10 $R/$t/julia --startup-file=no --project=$LIB -e 'using TraitWorld; println("members on chains: Vector{Int64} ", length(ccall(:jl_membership_entries_for, Any, (Any, Any, UInt), Vector{Int64}, Any, Base.get_world_counter())))' >> $L 2>&1
done
for shape in $SHAPES; do
  for k in $(seq $K); do
    for t in $A $B; do
      echo "$t: $(JULIA_DEPOT_PATH=$R/wt/w336r-depot/cost-$(basename $t):$R/.julia-depot: JULIA_PKG_OFFLINE=true timeout 300 nice -n 10 $R/$t/julia --startup-file=no --project=$LIB $H/prog/dispatchcost.jl $WITH $shape $N 2>&1 | tail -1)" >> $L
    done
  done
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
