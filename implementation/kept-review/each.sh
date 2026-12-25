#!/bin/bash
# each.sh <probe.jl> <case> [<case> ...]: one process a case, side by side
source "$(dirname "$0")/env.sh"; head_of; f=$1; shift; i=0
for c in "$@"; do i=$((i+1)); jl $PH/$f "$c" > $TMPDIR/each-$$-$i 2>&1 & done; wait
for k in $(seq $i); do cat $TMPDIR/each-$$-$k; rm $TMPDIR/each-$$-$k; done
