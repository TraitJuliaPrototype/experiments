#!/bin/bash
# the groups of logs/gen whose whole reading was killed, each function to its first fault: logs/gen-killed/<seed>.tsv, put together as all.tsv; a function that does not end even so is skipped (`KILLED seed function`)
#     tools-local/onnode.sh -c 40 -m 200G -t 1:00:00 -- <this>
source "$(dirname "$0")/common.sh"; o=$AH/logs/gen-killed; rm -rf $o; mkdir -p $o; header > $o/head; export FILTER=1 QUICK=1
one() { local s=$1 f=$o/$1.tsv skip= k; : > $f
  for k in 1 2 3; do SKIP=$skip timeout -k 1 ${LIM:-100} $J --project=$LIB -t 1 $AH/gen_union.jl $s 1 >> $f 2> /dev/null && return; h=$(grep -a "^BEGIN	$s	" $f | tail -1 | cut -f3); [ -z "$h" ] && return; echo "KILLED	$s	$h" >> $f; skip=$skip,$h; done; }
export -f one; export o J LIB AH; cat $AH/logs/gen/*.tsv | grep -a ^KILLED | cut -f2 | xargs -P 40 -I{} bash -c 'one {}'
