#!/bin/bash
# probes/trait_written.jl (finding 1200) in its modes, side by side: logs/trait_written.log (the base hangs on most rows: logs/instances-base.log).     tools-local/onnode.sh -c 10 -m 40G -t 0:10:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/trait_written.log; T=$(mktemp -d -p /p/tmp/$USER/tw/tjoin)
one() { export A=$1; m=$2; source $H/common.sh; { echo "== $3"; header; P=--project=$LIB; [ $A = plain ] && P=; timeout -s KILL 200 $J $P $H/probes/trait_written.jl $m 2>&1; } > $T/$4; }
(one plain unrelated "v1.13.2, S unrelated to X: the same types with no membership" 1) & (one plain under "v1.13.2, struct S <: X" 2) &
(one tjoin trait "the stage" 4) & (one tjoin proposal "the stage, the proposal laid over typejoin in the session" 5) & wait
cat $T/? > $L; rm -rf $T; cat $L
