#!/bin/bash
# m510-review: fuzz.jl, a process per seed.   TREE=<tree> [P=fuzz] fuzz.sh <first> <last> <steps>
source "$(dirname "$0")/common.sh"; cd $H; p=${P:-fuzz}; o=$H/logs/$p-$L.log; header > $o; t=$(tmpd)
$J -e 'using TraitWorld' >> $o 2>&1
seq $1 $2 | xargs -P ${PAR:-14} -I{} bash -c "timeout -k 5 ${TL:-900} $J ${T:+-t$T} $p.jl {} $3 > $t/{} 2>&1; r=\$?; [ \$r = 0 ] || echo \"seed {} exit \$r CRASH WRONG\" >> $t/{}"
for i in $(seq $1 $2); do head -c 7000 $t/$i; [ $(stat -c %s $t/$i) -gt 7000 ] && { echo; tail -1 $t/$i; }; done >> $o
echo "seeds right $(grep -aE '^seed.* right$' $o | sort -u | wc -l), wrong $(grep -aE '^seed.*WRONG$' $o | sort -u | wc -l), internal errors $(grep -ac 'Internal error' $o)" >> $o; tail -1 $o
