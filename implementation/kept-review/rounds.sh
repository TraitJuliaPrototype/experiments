#!/bin/bash
# rounds.sh <first seed> <seeds a process> <processes>
source "$(dirname "$0")/env.sh"; head_of; echo "PATCH=${PATCH:-} $*"; export PATCH; T=$TMPDIR/rounds-$$; mkdir -p $T
for i in $(seq 0 $(($3 - 1))); do jl $PH/rounds.jl $(($1 + i * $2)) $2 > $T/$i 2>&1 & done; wait
cat $T/* | grep '^SUM' | awk '{p+=$3;a+=$5;r+=$7;q+=$9} END{print "programs",p,"accepted",a,"rests",r,"reached",q}'; cat $T/* | grep '^R[E]' | cut -c1-400 | sort -k4 | head -${LINES_:-60}; grep -L '^SUM' $T/* | while read f; do echo "NOT ENDED: $(grep -m3 ERROR $f)"; done; rm -rf $T
