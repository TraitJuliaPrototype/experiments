#!/bin/bash
# m424-review (E-815): prog/cases.jl, each case in a process of its own.   cases.sh <label> [case ...]   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"
l=$1; shift; o=$H/logs/${PROG:-cases}-$l.log; header > $o; cd $H/prog
$J -e 'using TraitWorld' >> $o 2>&1
t=$(mktemp -d); export J PROG
cases=${*:-$($J ${PROG:-cases}.jl list)}
one() { timeout 200 $J ${PROG:-cases}.jl $1 > $2/$1.out 2> $2/$1.err; local e=$?
        [ $e = 0 ] || echo "  CRASH exit $e $(grep -m1 -oE 'Unreachable reached|signal [0-9]+|ERROR.*' $2/$1.err)  WRONG" >> $2/$1.out
        grep -q 'Internal error' $2/$1.err && echo "    $1: Internal error in the compiler: $(grep -m1 -A2 'Internal error' $2/$1.err | tail -2 | tr '\n' ' ' | cut -c1-200)" >> $2/$1.out; }
export -f one
for c in $cases; do echo $c $t; done | xargs -P ${PAR:-14} -L 1 bash -c 'one $0 $1'
for c in $cases; do cat $t/$c.out; done >> $o
echo "right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o)" >> $o; rm -rf $t; tail -1 $o
