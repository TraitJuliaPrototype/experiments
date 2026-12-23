#!/bin/bash
# w352 (E-708): prog/blocks.jl on two julia trees alternating process by process, K rounds, plain and beside the library.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <tree A> <tree B> <library tree> [K]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; A=$2; B=$3; LIB=$R/$4; K=${5:-5}; L=$H/logs/blocks-$label.log
v() { $R/$1/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null; }
echo "# blocks $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | A $A $(v $A), B $B $(v $B), library ${LIB#$R/} $(git -C $LIB log -1 --format=%h); K=$K" > $L
for k in $(seq $K); do
  for w in plain lib; do
    for t in $A $B; do
      lab=a; [ $t = $B ] && lab=b
      p=""; [ $w = lib ] && p="--project=$LIB"
      echo "$t: $(JULIA_DEPOT_PATH=$R/wt/w352-depot/costab-$lab:$R/.julia-depot: JULIA_PKG_OFFLINE=true timeout 300 nice -n 10 $R/$t/julia --startup-file=no $p $H/prog/blocks.jl $w 2>&1 | grep '^blocks:' | cut -c9-)" >> $L
    done
  done
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
