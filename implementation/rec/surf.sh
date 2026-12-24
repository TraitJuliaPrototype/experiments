#!/bin/bash
# finding 759's own case (../surf/order.jl) on both trees, each order in a session of its own.   onnode.sh -c 2 -m 16G -t 15:00 -- bash <this>
source "$(dirname "$0")/common.sh"; { header; for a in base stage; do tree $a; pk comp; for w in "" first infer call; do echo "== $a: $($J --project=$P $H/../surf/order.jl $w 2>&1 | head -4 | cut -c1-200)"; done; done; } > $H/logs/surf.log; cat $H/logs/surf.log
