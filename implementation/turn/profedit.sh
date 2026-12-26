#!/bin/bash
# profedit.jl on this stage's trees, engine on: logs/profedit-<arm>.log.   STAGE=base|switch|turn tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- bash <this>
export ENGINE=on; source "$(dirname "$0")/common.sh"; { header; $J --project=$LIB $AH/profedit.jl; } > $AH/logs/profedit-$STAGE.log 2>&1; grep "^==\|^edit" $AH/logs/profedit-$STAGE.log
