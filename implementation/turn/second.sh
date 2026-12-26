#!/bin/bash
# second.jl on this stage's trees: logs/second-<arm>.log.   STAGE=base|switch|turn tools-local/onnode.sh -c 4 -m 30G -t 20:00 -- bash <this>
export ENGINE=on; source "$(dirname "$0")/common.sh"; { header; $J --project=$LIB $AH/second.jl; } > $AH/logs/second-$STAGE.log 2>&1
