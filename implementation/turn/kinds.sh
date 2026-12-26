#!/bin/bash
# kinds.jl at the base and at the stage, one after the other: logs/kinds-<arm>.log.     tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd)
for a in ${ARMS:-base turn}; do ( export STAGE=$a ENGINE=on; source $H0/common.sh; { header; $J --project=$LIB $H0/kinds.jl; } > $H0/logs/kinds-$a.log 2>&1 ); done; tail -n 20 $H0/logs/kinds-*.log
