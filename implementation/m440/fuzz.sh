#!/bin/bash
# m440 (E-857): fuzz.jl, a process per seed.   fuzz.sh <label> <seeds> <families>   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; o=$H/logs/fuzz-$1.log; header > $o; t=$(mktemp -d); cd $H
$J -e 'using TraitWorld' >> $o 2>&1
seq $2 | xargs -P ${PAR:-14} -I{} bash -c "timeout 900 $J fuzz.jl {} $3 > $t/{} 2>&1 || echo '  CRASH  WRONG' >> $t/{}"
for i in $(seq $2); do cut -c1-400 $t/$i; done >> $o; rm -rf $t
echo "seeds right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o)" >> $o; tail -1 $o
