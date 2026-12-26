#!/bin/bash
# what a load ends (probes/ends.jl), for arms of julia.   tools-local/onnode.sh -c 8 -m 40G -t 40:00 -- bash <this> "<arm…>" <package…>     (ENVD: the environment; default comp's plain packages)
ARMS=$1; shift; H=$(cd "$(dirname "$0")" && pwd); mkdir -p $H/../../../cycle-tmp/ends
for a in $ARMS; do ( export A=$a; source $H/common.sh; E=${ENVD:-$W/edge-comp-work/env-real}; o=$W/cycle-tmp/ends/$a; $J --project=$E -e "using $(echo $* | tr ' ' ,)" > $o.pre 2>&1
  { header; LIST=$o.list $J --project=$E $H/probes/ends.jl $*; } > $o.log 2>&1 ) & done; wait
for a in $ARMS; do cat $H/../../../cycle-tmp/ends/$a.log; done
