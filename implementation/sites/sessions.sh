#!/bin/bash
# a session at a real prompt (S=upstream|target), in arms by turns, N runs of each after two that are not counted; the images first.   logs/sessions-<S><-LABEL>.log
#   an arm is <julia>[+all][+memo], as base+all.   S=upstream N=5 tools-local/onnode.sh -c 16 -m 80G -t 4:00:00 -- bash <this> <arm> <arm> …
H=$(cd "$(dirname "$0")" && pwd); D=$H/../arch/dossier; N=${N:-5}; s=${S:-upstream}; ARMS=($*); export X=/p/projects/coen/julia-trait-bound/wt/sites-tmp/sess${LABEL:+-$LABEL}; L=$H/logs/sessions-$s${LABEL:+-$LABEL}.log
run() { ( v=$1; F=; export A=${v%%+*}; case $v in *+all*) F=--compile-by-facts=all ;; esac; case $v in *+memo*) export JULIA_SITE_MEMO=1 ;; esac; source $H/common.sh; I=$D/session-next.jl; E=$WORK
  [ $s = upstream ] && { upstream; I=$D/session-plain.jl; E=$UP; }; w=$X/$v-$s; mkdir -p $w; cp $E/*.csv $w/; cd $w; rm -f $2.trace
  python3 $D/prompt.py --log $2.txt --tsv $2.tsv --trace $2.trace $I -- perf stat -x, -e instructions:u -o $2.perf $J $F --project=$E --banner=no --history-file=no --trace-compile=$2.trace --trace-compile-timing > /dev/null 2> $2.err ); }
{ for v in ${ARMS[@]}; do ( export A=${v%%+*}; source $H/common.sh; header ); done; for v in ${ARMS[@]}; do run $v warm1; run $v warm2; done
for i in $(seq 1 $N); do for k in $(seq 0 $((${#ARMS[@]} - 1))); do run ${ARMS[$(((k + i) % ${#ARMS[@]}))]} $i; done; done
for v in ${ARMS[@]:1}; do python3 $H/../price/pairs.py ${ARMS[0]} $v $N $X $s; done
for v in ${ARMS[@]}; do for i in $(seq 1 $N); do echo "TRACE $v run $i	$(sed -n 's/^#= *\([0-9.]*\) ms.*/\1/p' $X/$v-$s/$i.trace | awk '{s += $1; n++} END {printf "%d instances, %.2f s", n, s / 1000}')	$(grep instr $X/$v-$s/$i.perf | awk -F, '{printf "%.1f G instructions", $1 / 1e9}')"; done; done; cat /proc/loadavg; } > $L 2>&1; grep "^SUM\|^COMP\|^TRACE" $L
