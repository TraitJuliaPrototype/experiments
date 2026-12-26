#!/bin/bash
# count.jl over a module in parts, a process each. A reading that does not end in $LIM s is killed (some do not leave Julia's own type
# intersection), its entry read again to its first fault only, and the part goes on after it: logs/count-<module>/<part>
#     tools-local/onnode.sh -c 26 -m 180G -t 1:00:00 -- <this> <module> <parts>
source "$(dirname "$0")/common.sh"; M=$1 K=$2; o=$AH/logs/count-$M; rm -rf $o; mkdir -p $o; header > $o/head; lim=${LIM:-60}
case $M in TableCore|CSVCore|PlotCore|Backend|TraitArrayTools|ODECore) p=$ROOT/work;; *) source $AH/comp.sh; p=$PROJ; lim=${LIM:-60}; o=$AH/logs/count-$M;; esac
run() { # <file> <start> [QUICK]: 0 where it ended
  SHARD=$i/$K START=$2 QUICK=$3 $J --project=$p $AH/count.jl $M >> $1 2> $TMPDIR/part-$M-$i.err & local q=$! last= t=0 n
  while kill -0 $q 2> /dev/null; do sleep 5; n=$(wc -c < $1); [ "$n" = "$last" ] && t=$((t+5)) || t=0; last=$n; [ $t -ge $lim ] && [ $(tail -c +$((from+1)) $1 | grep -ac ^BEGIN) -gt 0 ] && { kill -9 $q; break; }; [ $t -ge 400 ] && { kill -9 $q; break; }; done
  wait $q 2> /dev/null; }
part() { i=$1; f=$o/$i; : > $f; s=1
  while :; do from=$(wc -c < $f); run $f $s && return; b=$(grep -a ^BEGIN $f | tail -1 | cut -f2); echo "KILLED	$b" >> $f; from=$(wc -c < $f); run $f $b 1; s=$((b+1)); done; }
for i in $(seq 0 $((K-1))); do part $i & done; wait
