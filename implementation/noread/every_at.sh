#!/bin/bash
# every_at.sh <every-<arm>.tsv> <out>: every_at.jl in N processes
source "$(dirname "$0")/common.sh"; export N=${N:-24} IN=$(realpath $1) H LIB J; O=$(mktemp -d $S/every-at-XXXX); export O
seq 0 $((N - 1)) | xargs -P $N -I{} bash -c 'ulimit -c 0; timeout 1500 $J --project=$LIB -t 1 $H/every_at.jl $IN {} $N > $O/{} 2> $O/{}.err; tail -n 1 $O/{} | grep -q "^done" || echo "shard {} did not end: $(tail -n 1 $O/{}.err | cut -c1-200)"'
cat $O/[0-9]* | grep "^WRONG\|^RAISES" | sort > $2; rm -rf $O; cut -f1 $2 | sort | uniq -c
