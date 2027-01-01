#!/bin/bash
# probes/recorded.jl on an arm: logs/recorded-<A>.log.     A=<arm> tools-local/onnode.sh -c 4 -m 20G -t 0:10:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/recorded-$A.log
{ header; for f in "" --compile-by-facts=all; do echo "== ${f:-the product setting}"; timeout -s KILL 200 $J $f --project=$LIB $H/probes/recorded.jl 2>&1; done; } > $L; cat $L
