#!/bin/bash
# TREE=... rows.sh <program>: a process per row
source "$(dirname "$0")/env.inc"; cd $H; o=logs/$1$TAG-$ARM.log; header > $o; t=$(mktemp -d -p $R/wt/t561r-depot); $J -e 'using TraitWorld'; n=$($J $1.jl count)
export t L; seq 1 $n | xargs -P ${PAR:-8} -I{} bash -c "timeout -k 5 300 $J $L $1.jl {} > $t/{} 2> $t/{}.err; r=\$?; [ \$r = 0 ] || echo \" WRONG exit \$r: \$(grep -aEm1 'Unreachable|signal|ERROR|Error' $t/{}.err | cut -c1-200)\" >> $t/{}"
for i in $(seq 1 $n); do head -c 600 $t/$i; done >> $o; rm -rf $t; echo "wrong $(grep -ac WRONG $o) of $n" >> $o; cut -c1-260 $o
