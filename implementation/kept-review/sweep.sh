#!/bin/bash
# sweep.sh <first seed> <seeds> <seeds a process> <processes side by side> [edits]: sweep.jl over many seeds; a process that does not end counts its last seed
source "$(dirname "$0")/env.sh"; head_of; echo "ENDS=${ENDS:-} $*"; T=$TMPDIR/sweep-$$; mkdir -p $T; export ENDS
one() { source $PH/env.sh; LIMIT=${LIMIT:-240}; jl $PH/sweep.jl $1 $2 $3 > $T/$1 2>&1 || echo "NOT ENDED at $(grep '^seed' $T/$1 | tail -1)" >> $T/$1; }
export -f one; export PH T ARM DEPOT_OF
seq $1 $3 $(($1 + $2 - 1)) | xargs -P $4 -I{} bash -c "one {} $3 $5"
cat $T/* | grep '^SUM' | tr -d ',' | awk '{for(i=2;i<NF;i+=2) n[$i]+=$(i+1)} END{for(k in n) print k, n[k]}' | sort
cat $T/* | grep -A2 '^VERDICT\|^INSTANCE\|^ERROR\|^NOT ENDED' | cut -c1-500 | head -${LINES_:-150}; rm -rf $T
