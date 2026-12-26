#!/bin/bash
# the reviewer's groups again, at unions: logs/<label>/<i>.tsv, a process each. A group that gives no line in $LIM s is killed (`KILLED seed`: some readings do
# not leave Julia's own type intersection) and the part goes on after it.   [ALT=1] tools-local/onnode.sh -c 40 -m 200G -t 1:00:00 -- <this> [label]
source "$(dirname "$0")/common.sh"; o=$AH/logs/${1:-gen}; rm -rf $o; mkdir -p $o; header > $o/head; lim=${LIM:-45}; export FILTER=1
part() { local i=$1 f=$o/$1.tsv s n q t last c; n=$(wc -l < $I/engrev/logs/gen-on/$i.tsv); s=$(head -1 $I/engrev/logs/gen-on/$i.tsv | cut -f1); local e=$((s+n)); : > $f
  while [ $s -lt $e ]; do
    local from=$(wc -c < $f); $J --project=$LIB -t 1 $AH/gen_union.jl $s $((e-s)) >> $f 2> $TMPDIR/gen-$i.err & q=$!; t=0; last=
    while kill -0 $q 2> /dev/null; do sleep 3; c=$(wc -c < $f); [ "$c" = "$last" ] && t=$((t+3)) || t=0; last=$c; [ $t -ge $lim ] && [ $c -gt $from ] && break; [ $t -ge 300 ] && break; done
    kill -0 $q 2> /dev/null || { wait $q; break; }
    kill -9 $q; wait $q 2> /dev/null; s=$(grep -a ^BEGIN $f | tail -1 | cut -f2); echo "KILLED	$s" >> $f; s=$((s+1))
  done; }
for i in $(seq 0 39); do part $i & done; wait
