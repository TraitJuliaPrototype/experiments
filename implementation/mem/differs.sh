#!/bin/bash
# differs.sh [first seed] [files] [programs a file]: the review's generated programs (../kept-review/rounds.jl, many.jl) built with the trial (MEM), many to a binary;
# how many print something else than in a session.   tools-local/onnode.sh -c 14 -- env MEM=pre bash <here>/differs.sh 1000 12 40
# WIDE=1: the wider generator, widen.jl; WIDE=2: with the ways of escape.jl
source "$(dirname "$0")/env.sh"; head_of; export KEPT; K=${KEPT:-$R/wt/krv-exp/implementation/kept-review}; export KEPT=$K
F=${1:-1000}; N=${2:-12}; P=${3:-40}; D=$TMPDIR/differs-$$; mkdir -p $D; echo "seeds $F to $((F + N * P - 1))"
$J --startup-file=no --project=$TWP $([ "${WIDE:-0}" != 0 ] && echo $H/widen.jl || echo $K/many.jl) $D $F $P $N; BLOCKS=1 MEMLOG=1 $J --startup-file=no --project=$TWP $H/trim.jl $D/*.jl > $D/out 2>&1; grep "refused\|PROGRAMS\|ERROR\|END\|TRIP\|NONOTES" $D/out | cut -c1-600
n=$(grep -c "PROGRAMS" $D/out); [ $n = $((2 * N)) ] || echo "NOT ALL COMPARED: $n of $((2 * N)) runs"
bad=$(grep '^ *PROGRAMS' $D/out | sed 's/.* //' | tr ',' '\n' | grep '^G' | sort -u)
echo "SUM programs $((N * P)), files accepted $(grep -c accepted $D/out) of $N, programs that differ $(echo -n "$bad" | grep -c .): $(echo $bad)"; rm -rf $D
