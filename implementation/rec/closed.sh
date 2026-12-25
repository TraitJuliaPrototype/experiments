#!/bin/bash
# closed.jl on the base's julia with the stage's sources in the session's compiler (patch.jl), for bounds of frames passed over (0: Julia's rule).   onnode.sh -c 12 -m 60G -t 30:00 -- bash <this> <out>
source "$(dirname "$0")/common.sh"; o=$W/closed-$1; rm -rf $o; mkdir -p $o; tree stage; pk comp
for p in ${PS:-0 3}; do for c in ${CASES:-wrap genc mut1 tup va nest cps2 cps3 held3 held4 held5 data3 data5}; do ( PASS=$p timeout ${TL:-60} $J --project=$P -L $H/patch.jl $H/closed.jl $c > $o/$p-$c 2>&1 || echo "CLOSED $c EXIT $?" >> $o/$p-$c ) & while [ $(jobs -r | wc -l) -ge ${JOBS:-12} ]; do wait -n; done; done; done; wait
{ header; for p in ${PS:-0 3}; do echo "== frames passed over at most $p"; for c in ${CASES:-wrap genc mut1 tup va nest cps2 cps3 held3 held4 held5 data3 data5}; do grep -h "^CLOSED\|^ERROR" $o/$p-$c | cut -c1-200; done; done; } > $H/logs/closed-$1.log; cat $H/logs/closed-$1.log
