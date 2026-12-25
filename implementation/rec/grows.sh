#!/bin/bash
# grows.jl on the trees.   onnode.sh -c 6 -m 30G -t 15:00 -- bash <this> [label]
source "$(dirname "$0")/common.sh"; o=$W/grows$1; mkdir -p $o
X=${ARMS:-base.facts stage.facts vanilla.plain base.verdict stage.verdict}
for a in $X; do ( tree ${a%.*}; [ ${a#*.} = verdict ] && { pk comp; J="$J --project=$P"; }; $J $H/grows.jl ${a#*.} > $o/$a 2>&1 ) & done; wait
{ header; for a in $X; do echo "== $a"; cut -c1-300 $o/$a; done; } > $H/logs/grows${1:+-$1}.log; cat $H/logs/grows${1:+-$1}.log
