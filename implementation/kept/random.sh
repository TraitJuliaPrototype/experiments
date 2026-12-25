#!/bin/bash
# random.sh [edits per process] [sessions]: random edits against a check from nothing (random.jl), two processes a comparison (sides.jl): four pairs of edits between two
# checks, two of them on the smaller program; then sessions with one edit before the first check, over the image an earlier session's checks left
source "$(dirname "$0")/env.sh"; head_of; N=${1:-25}; S=${2:-24}; T=$TMPDIR/random${NAME:-}; rm -rf $T; mkdir -p $T; cd $WORK; export SEED=${SEED:-0} T N
export Q="$J --startup-file=no --project=$WORK $KH/random.jl"
$Q list $T/edits > /dev/null; for k in $(seq 600); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done
echo "edits offered: $(wc -l < $T/edits)"
one() { local side=$1 mode=$2 k=$3 t=main; [ $mode = within ] && [ $k -gt 2 ] && t=second
  export SIDE=$side ANSWERS=$T/$mode-$k.$side TARGET=$t
  if [ $mode = within ]; then $Q within $((SEED + k)) $N $T/edits; else $Q across $((SEED + 100 + k)) $T/edits; fi > $T/$mode-$k.$side.out 2>&1; }; export -f one
{ for k in 1 2 3 4; do echo "keep within $k"; echo "never within $k"; done; for k in $(seq $S); do echo "keep across $k"; echo "never across $k"; done; } | xargs -P ${P:-8} -L1 bash -c 'one $0 $1 $2'
for m in within across; do l=(); for f in $T/$m-*.keep; do l+=($f ${f%.keep}.never); done; echo "$m: $(python3 $KH/sides.py ${l[@]})"; done
echo "sessions that loaded an image: $(cat $T/across-*.keep.out | grep -c '^loaded true') of $S; ERRORS $(cat $T/*.out | grep -c '^ERROR')"
