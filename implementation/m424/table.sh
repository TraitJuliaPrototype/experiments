#!/bin/bash
# m424 (E-790): the probe table, each case in a process of its own.   table.sh <label> [case ...]   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"
l=$1; shift; o=$H/logs/table-$l.log; header > $o; cd $H
$J -e 'using TraitWorld' >> $o 2>&1
t=$(mktemp -d)
cases=${*:-$($J -e 'include("cases.jl"); print(join(sort!(collect(keys(CASES))), " "))')}
one() { local r; r=$(timeout 200 $J probe.jl $1 $2 2> $3/$1-$2.err); local e=$?
        [ $e = 0 ] || r="$r CRASH $(grep -m1 -oE 'Unreachable reached|signal [0-9]+|ERROR.*' $3/$1-$2.err) exit $e"
        [ $e = 0 ] || r="$r  WRONG"; echo "$r" > $3/$1-$2.out; }
export -f one; export J
for c in $cases; do echo $c plain $t; echo $c try $t; done | xargs -P ${PAR:-8} -L 1 bash -c 'one $0 $1 $2'
for c in $cases; do cat $t/$c-plain.out $t/$c-try.out; done >> $o
echo "right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o)" >> $o
rm -rf $t; tail -1 $o
