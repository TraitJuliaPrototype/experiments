#!/bin/bash
# m440-review (E-866): rand.jl, a process per seed.   TREE=<tree> rand.sh <first seed> <last seed> <steps>
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/rand-$L${4:+-$4}.log; header > $o; t=$(mktemp -d)
$J -e 'using TraitWorld' >> $o 2>&1
seq $1 $2 | xargs -P ${PAR:-14} -I{} bash -c "timeout -k 5 ${TL:-900} $J rand.jl {} $3 > $t/{} 2>&1 || echo '  CRASH  WRONG' >> $t/{}"
for i in $(seq $1 $2); do head -c 4000 $t/$i; done >> $o; rm -rf $t
echo "seeds right $(grep -c '^seed.*right$' $o), wrong $(grep -cE '(^seed.*|CRASH  )WRONG$' $o)" >> $o; tail -1 $o
