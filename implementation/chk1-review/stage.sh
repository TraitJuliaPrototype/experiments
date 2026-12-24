#!/bin/bash
# chk1-review: the scripts of ../ne8 (the corpus, the cores) on this stage's trees: a copy whose depots and environments lie under
# wt/chk1r-depot, its logs here (as ../ne9/stage.sh).
#     [LIB=wt/chk1-base] tools-local/onnode.sh -c 8 -m 40G -t 2:00:00 -- bash <this> <script of ne8> <label> [args…]
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd); D=$W/chk1r-depot
export JT=$(cd ${JT:-$W/ftb-julia2} && pwd) LIB=$(cd ${LIB:-$W/chk1-snap} && pwd)
A=$(basename $JT)-$(basename $LIB); S=$H/../chk1r-tmp-$A-$2-$(basename $1 .sh); rm -rf $S; mkdir -p $S      # (not committed)
for f in $H/../ne8/*; do [ $(basename $f) = logs ] || cp -r $f $S/; done; ln -s $H/logs $S/logs
sed -i "s#\$R/wt/ne8-depot#$D/stage#g; s#\$W/ne8-depot#$D/stage#g; s#wt/ne8-exp/implementation/ne8#$S#g" $S/*.sh
sed -i "s#/[^\"]*/wt/ne8-tw#$LIB#" $S/env/Manifest.toml
# (what is kept is one list of questions since ne8b)
grep -q '^struct KeptAsk' $LIB/src/bounds.jl && sed -i 's/length(K.lookups), " lookups, ", length(K.code), " code, ", length(K.bindings), " bindings, "/join([string(count(q -> q.kind === k, K.asks), " ", k) for k in unique(q.kind for q in K.asks)], ", "), "; "/' $S/keepsize.sh
sed -i "s/xargs -P 4/xargs -P \${JOBS:-4}/" $S/rows.sh
export DEPOT=${DEPOT:-$D/stage-$A-${SETTING:-on}}; mkdir -p $DEPOT
s=$1; shift; bash $S/$s "$@"; e=$?; rm -rf $S; exit $e
