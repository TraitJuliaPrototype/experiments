#!/bin/bash
# base.sh [edits] [seed]: random edits (random.jl), each checked from nothing on the base and on the stage: the verdicts, the numbers of refusals, of errors printed by
# name and of calls that raise, side by side. Four processes a side
source "$(dirname "$0")/env.sh"; head_of; T=$TMPDIR/random; N=${1:-80}; O=$TMPDIR/base; rm -rf $O; mkdir -p $O
[ -s $T/edits ] || bash $KH/j.sh $KH/random.jl list $T/edits > /dev/null
shuf --random-source=<(yes ${2:-1}) -n $N $T/edits > $O/all; split -n l/4 $O/all $O/part-
export SIDE=never; for a in b j; do for p in $O/part-??; do k=${p##*-}; TARGET=$([[ $k < ac ]] && echo main || echo second) bash $KH/$a.sh $KH/random.jl nothing $p > $O/$a-$k 2> $O/$a-$k.err & done; done; wait
for k in aa ab ac ad; do paste $O/b-$k $O/j-$k; done | awk -F'\t' '$1 == $3 && $2 == $4 { same++; if ($2 ~ /^refused/) ref++; if ($2 ~ /^not asked/) na++; next } { print "DIFFERENT " $1 "\n   base  " $2 "\n   stage " $4 } END { print "the same: " same+0 ", of them refused " ref+0 ", not asked " na+0 }'
