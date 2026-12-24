#!/bin/bash
# hof.jl on the trees.   onnode.sh -c 6 -m 30G -t 20:00 -- bash <this> [label]
source "$(dirname "$0")/common.sh"; o=$W/hof$1; mkdir -p $o
X=${ARMS:-base.facts stage.facts base.plain stage.plain vanilla.plain base.verdict stage.verdict}
for a in $X; do ( tree ${a%.*}; [ ${a#*.} = verdict ] && { pk comp; J="$J --project=$P"; }; $J ${PATCH:+-L $PATCH} $H/hof.jl ${a#*.} > $o/$a 2>&1 ) & done; wait
{ header; for a in $X; do echo "== $a"; cut -c1-260 $o/$a; done; } > $H/logs/hof${1:+-$1}.log; grep "^==\|WIDE\|ORDER\|TOTAL\|rror" $H/logs/hof${1:+-$1}.log
