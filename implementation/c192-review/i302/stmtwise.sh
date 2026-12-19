#!/bin/bash
# Open issue 302: run stmtwise.jl on a julia tree under a memory watchdog. The process is killed once its resident set
# passes LIMIT_GB (default 10); every 5 s a line `RSS <s> <MB> <the last BEGIN>` goes to <log>.rss.
#     tools-local/onnode.sh -c 2 -m 14G -t 0:40:00 -- bash <this> <label> <julia tree> [first line] [last line]
# Logs: ../logs/i302-<label>.log (the statements), .rss (the watchdog).
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; shift 2
LIMIT_KB=$(( ${LIMIT_GB:-10} * 1024 * 1024 ))
L=$H/../logs/i302-$label.log; W=$L.rss
TF=$T/Compiler/test/inference.jl
echo "# $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $T $(git -C $T log -1 --format=%h) limit ${LIMIT_GB:-10} GB args $*" > $W
s=$(date +%s)
JULIA_NUM_THREADS=1 nice -n 10 $T/julia --check-bounds=yes --startup-file=no --depwarn=error $H/stmtwise.jl $TF $L "$@" >> $W 2>&1 &
pid=$!
n=0
while kill -0 $pid 2>/dev/null; do
  rss=$(awk '/VmRSS/{print $2}' /proc/$pid/status 2>/dev/null)
  if [ -n "$rss" ]; then
    if [ $(( n % 5 )) -eq 0 ]; then echo "RSS $(( $(date +%s) - s )) $(( rss / 1024 )) $(grep '^BEGIN' $L 2>/dev/null | tail -1 | cut -c1-80)" >> $W; fi
    if [ $rss -gt $LIMIT_KB ]; then
      echo "KILLED at $(( $(date +%s) - s )) s, rss $(( rss / 1024 )) MB, in: $(grep '^BEGIN' $L | tail -1)" | tee -a $W
      kill -9 $pid
    fi
  fi
  n=$(( n + 1 )); sleep 1
done
wait $pid; echo "exit $? ($(( $(date +%s) - s )) s)" >> $W
tail -2 $W; tail -3 $L
