#!/bin/bash
# turns.sh [n]: base and stage by turns, n times: a new session's first check of the target program and of a second one, with the streams files and a
# terminal; then a new session's first quick binary. Both stores filled before (`again.sh` for the checks, a first binary for the prepared image)
source "$(dirname "$0")/env.sh"; head_of; N=${1:-3}; T=$R/wt/keep-tmp/turns; mkdir -p $T
strip() { sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g' | grep " ms"; }
for a in b j; do bash $KH/$a.sh $KH/ask.jl > /dev/null; bash $KH/$a.sh $KH/binary.jl $T/$a > /dev/null; done
for d in ${JULIA_DEPOT_PATH%%:*}; do for k in $(seq 300); do ls $d/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; done
for i in $(seq $N); do for a in b j; do
  [ $a = b ] && echo "== base" || echo "== stage"
  echo -n "files: "; bash $KH/$a.sh $KH/ask.jl 2>&1 < /dev/null > $T/o; strip < $T/o | tr '\n' ' '; echo
  echo -n "terminal: "; script -qec "bash $KH/$a.sh $KH/ask.jl" /dev/null < /dev/null | strip | tr '\n' ' '; echo
  bash $KH/$a.sh $KH/binary.jl $T/$a 2>&1 | strip
  for k in $(seq 100); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done
done; done; cat /proc/loadavg
