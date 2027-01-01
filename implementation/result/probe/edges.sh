#!/bin/bash
# edges.jl on both arms     tools-local/onnode.sh -c 4 -m 30G -t 0:40:00 -- bash <this>     logs/edges.log
P=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound
one() { ( [ $1 = base ] && export JT=$R/wt/tjoin-julia ROOT=$R/wt/tjoin-root; source $P/common.sh; header; T=$(mktemp -d); cp $ROOT/work/*.csv $T; cd $T; $J --project=$ROOT/work $P/edges.jl 2>&1 | grep -v '^\[ Info\|^[┌│└]\|^ *$\|dependenc'; rm -rf $T ); }
source $P/common.sh; for a in base result; do echo "== $a"; one $a; done 2>&1 | tee $L/edges.log
