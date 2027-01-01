#!/bin/bash
# probes/taken_back.jl in the product setting and under `all`: logs/taken_back-<tree>.log.     tools-local/onnode.sh -c 4 -m 30G -t 0:20:00 -- bash <this> [base|tjoin ...]
H=$(cd "$(dirname "$0")" && pwd)
for a in ${@:-base tjoin}; do ( A=$a; source $H/common.sh; L=$H/logs/taken_back-$a.log; header > $L
  for f in "" --compile-by-facts=all; do echo "== ${f:-the product setting}"; timeout -s KILL 300 $J $f --project=$LIB $H/probes/taken_back.jl 2>&1 | head -40; done >> $L; cat $L ); done
