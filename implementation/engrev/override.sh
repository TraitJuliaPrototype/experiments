#!/bin/bash
# override.sh <shards>   LABEL=<name of its directory, default the engine>;   ENGINE=on: the calls of the engine's record;  <shards> sigs: only write them;  ENGINE=off <shards> with: replay them
source "$(dirname "$0")/common.sh"; k=$1 m=${2:-}; o=$AH/logs/override-${LABEL:-$ENGINE}${m:+-$m}; mkdir -p $o; header > $o/head; f=$AH/logs/sigs.tsv
for i in $(seq 0 $((k-1))); do $J --project=$LIB -t 1 $AH/override.jl $i $k ${m:+$m $f} > $o/$i.tsv 2> $o/$i.err & done; wait
[ "$m" = sigs ] && cat $o/*.tsv > $f; tail -qc 3000 $o/*.err | tail -c 6000 > $o/err-tail; rm $o/*.err
