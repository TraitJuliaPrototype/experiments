#!/bin/bash
# finding 1026: ../switch/sortedit.jl with its result written (rule 5) on this stage's trees, engine on: logs/sortedit-<arm>.log.   STAGE=base|switch|turn tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- bash <this>
export ENGINE=on; source "$(dirname "$0")/common.sh"; { header; $J --project=$LIB $AH/sortedit.jl; } > $AH/logs/sortedit-$STAGE.log 2>&1; head -8 $AH/logs/sortedit-$STAGE.log
