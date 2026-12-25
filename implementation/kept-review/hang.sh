#!/bin/bash
source "$(dirname "$0")/env.sh"; head_of; for c in one two three four; do jl $PH/hang.jl $c > $TMPDIR/hang-$ARM-$c 2>&1 & done; wait
for c in one two three four; do grep "answered" $TMPDIR/hang-$ARM-$c || echo "$c: no answer in $LIMIT s; the process was in: $(grep -o '_reached_codes\|_hidden_recursion' $TMPDIR/hang-$ARM-$c | sort | uniq -c | tr '\n' ' ')"; done
