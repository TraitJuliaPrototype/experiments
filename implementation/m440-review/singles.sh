#!/bin/bash
# m440-review (E-865): the cases, each in a process of its own.   TREE=<tree> singles.sh [case ...]
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/singles-$L.log; t=$(mktemp -d)
$J -e 'using TraitWorld'
[ $# = 0 ] && header > $o || o=$t/all
cases=${*:-$($J -e 'include("cases.jl"); print(join(sort!(collect(keys(CASES))), " "))')}
echo $cases | tr ' ' '\n' | xargs -P ${PAR:-8} -I{} bash -c "timeout -k 5 ${TL:-600} $J -t 1,1 singles.jl {} > $t/{} 2> $t/{}.err; echo \"  exit \$?, internal errors \$(grep -c 'Internal error' $t/{}.err), overflows \$(grep -c 'detected a stack overflow' $t/{}.err)\" >> $t/{}; grep -v 'stack overflow' $t/{}.err | grep -m3 -A3 -E 'Internal error|ERROR|signal' >> $t/{}"
for c in $cases; do cut -c1-500 $t/$c | head -${LINES_:-90}; done >> $o; [ $# = 0 ] || cat $o
echo "right $(grep -c '   right$' $o), wrong $(grep -c '   WRONG' $o)"; rm -rf $t
