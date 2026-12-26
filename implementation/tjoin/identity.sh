#!/bin/bash
# probes/identity.jl on an arm: logs/identity-<A>.log.     A=<arm> tools-local/onnode.sh -c 4 -m 20G -t 0:10:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/identity-$A.log
{ header; for f in "" --compile-by-facts=all; do echo "== ${f:-the product setting}"; timeout -s KILL 200 $J $f --project=$LIB $H/probes/identity.jl 2>&1; done; } > $L; cat $L
