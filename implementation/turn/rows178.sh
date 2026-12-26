#!/bin/bash
# finding 1026: rows178.jl at the base and at the stage, side by side on one node: logs/rows178-<arm>.log.     tools-local/onnode.sh -c 8 -m 60G -t 1:30:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd)
for a in ${ARMS:-base turn}; do ( export STAGE=$a ENGINE=on; source $H0/common.sh; { header; $J --project=$LIB $H0/rows178.jl; } > $H0/logs/rows178-$a.log 2>&1 ) & done; wait; grep -H "^==" $H0/logs/rows178-*.log
