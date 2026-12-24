#!/bin/bash
# tools-local/onnode.sh -c 16 -m 80G -t 40:00 -- bash <this> [case…]
set -e; source "$(dirname "$0")/common.sh"; arm typed; o=$WORK/orders; rm -rf $o; mkdir -p $o; n=100
for c in ${*:-types pre typeinf_type typeinf_ext typeinf_none member+pre which+pre whichl+pre prefit+pre preg prelin abs2+pre pow+pre preabs2+pre infer_abs2_caller+pre}; do n=$((n+1)); $J --project=$PROJ $D/orders.jl $c > $o/$n 2>&1 & done; wait
{ header; grep -hv "Core.implements\|^ *\[[0-9]*\]\|^ *@ " $o/*; } > $LOGS/orders.log
