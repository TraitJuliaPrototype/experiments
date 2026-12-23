#!/bin/bash
# m424-review (E-824): prog/fuzz.jl, a process per seed.   fuzz.sh <label> <seeds> <families> [app]   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; l=$1; o=$H/logs/fuzz$4-$l.log; header > $o; t=$(mktemp -d); cd $H/prog
$J -e 'using TraitWorld' >> $o 2>&1
seq $2 | xargs -P 14 -I{} bash -c "timeout 900 $J fuzz.jl {} $3 $4 > $t/{} 2>&1 || echo '  CRASH  WRONG' >> $t/{}"
for i in $(seq $2); do cut -c1-400 $t/$i; done >> $o; rm -rf $t
echo "seeds right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o)" >> $o; tail -1 $o
