#!/bin/bash
# each case of bad680.jl in a session of its own.   SETTING=on [LIB=] onnode.sh -c 2 -m 12G -t 30:00 -- bash <this> <label>
source "$(dirname "$0")/common.sh"; { header; for c in ok1 ok2 bad1 bad2 bad3 bad4 bad5 bad6 bad7 bad8; do $J --project=$LIB $H/bad680.jl $c 2>&1 | grep '^== '; done; } > $LOGS/bad680-$1.log
