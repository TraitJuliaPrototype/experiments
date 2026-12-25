#!/bin/bash
# rests.sh <first seed> <seeds a process> <processes>: finding 953: generated programs whose check leaves code that rests on ended code (../kept-review/rounds.jl), and the
# review's trimmed programs b1 to b3, c1, c2 (../kept-review/trim), each binary against its session
#   tools-local/onnode.sh -c 16 -- bash -c 'source <here>/built.sh; bash <here>/rests.sh 0 60 16'
source "$(dirname "$0")/env.sh"; head_of; echo "seeds $*"; K=$H/../kept-review; O=$TMPDIR/rests-$$; mkdir -p $O
$J --startup-file=no --project=$TWP -e 'using TraitWorld'
for i in $(seq 0 $(($3 - 1))); do $J --startup-file=no --project=$TWP $K/rounds.jl $(($1 + i * $2)) $2 > $O/$i 2>&1 & done; wait
cat $O/* | grep '^SUM' | awk '{p+=$3;a+=$5;r+=$7;q+=$9} END{print "programs",p,"accepted",a,"rests",r,"reached",q}'; cat $O/* | grep '^R[E]' | cut -c1-300 | sort -k4; grep -L '^SUM' $O/* | while read f; do echo "NOT ENDED: $(grep -m3 ERROR $f)"; done
$J --startup-file=no --project=$TWP $H/trim.jl $K/trim/{b1,b2,b3,c1,c2}.jl; rm -rf $O
