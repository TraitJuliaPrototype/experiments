#!/bin/bash
# probes/uses.jl on an arm: logs/uses-<A>.log.     A=<arm> tools-local/onnode.sh -c 4 -m 20G -t 0:15:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/uses-$A.log
{ header; timeout -s KILL 600 $J --project=$LIB $H/probes/uses.jl 2>&1; } > $L; cat $L
