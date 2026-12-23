#!/bin/bash
# chk1: ../ne10/probes.sh (every program of the attacks of stages ne9, ne10 and their reviews; FUZZ=1: the random programs) on this stage's
# trees, its logs moved here.   LIBS="chk1-tw chk1-base" tools-local/onnode.sh -c 10 -m 40G -t 40:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd); T=$H/../ne10/chk1-probes-$1${FUZZ:+-fuzz}.sh
sed "s#\$W/ne10-depot/probe#$W/chk1-depot/probe${FUZZ:+-fuzz}#; s#^HH=.*pwd); W#HH=$H/../ne10; W#" $H/../ne10/probes.sh > $T
export JT=${JT:-$W/ftb-julia2} LIBS=${LIBS:-chk1-tw}; bash $T $1; rm $T; mv $H/../ne10/logs/*-$1-chk1-* $H/logs/ 2>/dev/null
