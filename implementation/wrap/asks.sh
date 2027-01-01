#!/bin/bash
# probes/asks.jl on an arm: logs/asks-<A>.log.     A=<arm> tools-local/onnode.sh -c 4 -m 20G -t 0:10:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/asks-$A.log
{ header; for f in "" --compile-by-facts=all; do echo "#### ${f:-the product setting}"; timeout -s KILL 300 $J $f --project=$LIB $H/probes/asks.jl 2>&1; done; } > $L; cat $L
