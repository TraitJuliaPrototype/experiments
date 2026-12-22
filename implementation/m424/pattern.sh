#!/bin/bash
# m424 (E-791): the pattern's cases, a process each.   pattern.sh <label> [case ...]   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"
l=$1; shift; o=$H/logs/pattern-$l.log; header > $o; cd $H; $J -e 'using TraitWorld' >> $o 2>&1; t=$(mktemp -d)
cases=${*:-$($J pattern.jl list)}
one() { local r; r=$(timeout 200 $J pattern.jl $1 2> $2/$1.err); local e=$?; [ $e = 0 ] || r="$r CRASH $(grep -m1 -oE 'Unreachable reached|signal [0-9]+|ERROR.*' $2/$1.err) exit $e  WRONG"; echo "$r" > $2/$1.out; }
export -f one; export J
for c in $cases; do echo $c $t; done | xargs -P ${PAR:-8} -L 1 bash -c 'one $0 $1'
for c in $cases; do cat $t/$c.out; done >> $o
echo "right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o)" >> $o; rm -rf $t; tail -1 $o
