#!/bin/bash
# random.sh [edits per process] [sessions]: random edits against a check from nothing (random.jl): four processes of edits between two checks, two of them on the
# smaller program; then sessions with one edit before the first check, four at a time, over the image an earlier session's checks left
source "$(dirname "$0")/env.sh"; head_of; N=${1:-25}; S=${2:-24}; T=$TMPDIR/random; rm -rf $T; mkdir -p $T; cd $WORK; SEED=${SEED:-0}
Q="$J --startup-file=no --project=$WORK $KH/random.jl"
$Q list $T/edits > /dev/null; for k in $(seq 600); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done
echo "edits offered: $(wc -l < $T/edits)"
for k in 1 2 3 4; do TARGET=$([ $k -le 2 ] && echo main || echo second) $Q within $((SEED + k)) $N > $T/within-$k 2>&1 & done; wait
for k in $(seq $S); do echo $k; done | xargs -P 4 -I{} bash -c "$Q across \$(($SEED + 100 + {})) $T/edits > $T/across-{} 2>&1"
cat $T/within-* > $T/within; cat $T/across-* > $T/across
for m in within across; do echo "$m: same $(grep -c '^same' $T/$m), of them refused $(grep -c '^same.* refused ' $T/$m), another text $(grep -c '^same but' $T/$m); different $(grep -c '^DIFFERENT' $T/$m); not asked $(grep -c '^not asked' $T/$m); loaded $(grep -c '^loaded true' $T/$m)"; done
grep -h -A40 '^DIFFERENT' $T/within $T/across | cut -c1-300 | head -${LINES_:-200}; grep -h '^ERROR\|^not asked' $T/within $T/across | cut -c1-300 | head -20
