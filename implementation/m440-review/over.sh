#!/bin/bash
# m440-review (E-867): over.jl, a process per overflow.   TREE=<tree> over.sh <n>
source "$(dirname "$0")/common.sh"; cd $H; o=logs/over-$L.log; header > $o; $J -e 'using TraitWorld'; t=$(mktemp -d)
for c in tuple plain third none; do for i in $(seq $1); do echo "$c $i"; done; done | xargs -P 8 -L1 bash -c "timeout -k 5 40 $J -t 1,1 over.jl \$0 \$1 > $t/\$0-\$1 2> $t/\$0-\$1.err || echo \"\$0 \$1: exit \$? \$(grep -m1 -E 'signal|ERROR' $t/\$0-\$1.err)\" >> $t/\$0-\$1"
cat $t/*[0-9] | sort >> $o; rm -rf $t; echo "right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o), no answer $(grep -c 'exit' $o)" >> $o
