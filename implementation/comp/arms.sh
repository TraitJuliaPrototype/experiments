#!/bin/bash
# comp: one julia script in each arm, once per argument, four at a time.   ARMS="plain typed" tools-local/onnode.sh -c 4 -m 40G -t 20:00 -- bash <this> <file> [argument…]
source "$(dirname "$0")/common.sh"; f=$1; shift; o=$WORK/arms-$$; mkdir -p $o
for a in ${ARMS:-plain vanilla typed}; do for x in "${@:--}"; do ( arm $a; { echo "== $a $x"; $J --project=$PROJ $f $x 2>&1; } > "$o/$a-${x//[^A-Za-z0-9]/_}" ) & while [ $(jobs -r | wc -l) -ge ${JOBS:-4} ]; do wait -n; done; done; done; wait
for a in ${ARMS:-plain vanilla typed}; do for x in "${@:--}"; do cat "$o/$a-${x//[^A-Za-z0-9]/_}"; done; done; rm -r $o
