#!/bin/bash
# ne8-review: the stage's own scripts (../ne8) on another julia or library: a copy whose depots and environments lie under
# wt/ne8r-depot, its logs here.
#     JT=wt/w352-julia LIB=wt/ne8-tw tools-local/onnode.sh -c 8 -m 40G -t 2:00:00 -- bash <this> <script of ne8> <label> [args…]
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd); D=$W/ne8r-depot
export JT=$(cd ${JT:-$W/w352-julia} && pwd) LIB=$(cd ${LIB:-$W/ne8-tw} && pwd)
A=$(basename $JT)-$(basename $LIB); S=$H/../ne8r-tmp-$A-$2-$(basename $1 .sh); rm -rf $S; mkdir -p $S      # (not committed)
for f in $H/../ne8/*; do [ $(basename $f) = logs ] || cp -r $f $S/; done; ln -s $H/logs $S/logs
sed -i "s#\$R/wt/ne8-depot#$D/stage#g; s#\$W/ne8-depot#$D/stage#g; s#wt/ne8-exp/implementation/ne8#$S#g" $S/*.sh
sed -i "s#/[^\"]*/wt/ne8-tw#$LIB#" $S/env/Manifest.toml
export DEPOT=${DEPOT:-$D/stage-$A-${SETTING:-on}}; mkdir -p $DEPOT
s=$1; shift; bash $S/$s "$@"; e=$?; rm -rf $S; exit $e
