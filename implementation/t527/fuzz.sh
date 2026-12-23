#!/bin/bash
# t527 (E-911): fuzz.jl in PAR processes.    TREE=wt/<tree> [PAR=8] fuzz.sh <first> <last> <seeds per process>
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/fuzz-$1-$2-$L.log; header > $o; t=$(mktemp -d -p $R/wt/t527-depot); export JULIA_NUM_THREADS=1
$J -e 'using TraitWorld'
one() { timeout -k 5 1500 $J fuzz.jl $1 $(($1 + $2 - 1)) > $t/$1.o 2> $t/$1.e; e=$?; [ $e = 0 ] || echo "from $1: exit $e at seed $(tail -c 2000 $t/$1.e | grep -aoE '^[0-9 ]+|[0-9]+ $' | tail -1 | tr -s ' ' | tail -c 12) WRONG $(grep -am1 -oE 'signal [0-9]+|ERROR.*|Unreachable.*' $t/$1.e | cut -c1-200)" >> $t/$1.o; }
export -f one; export J t
seq $1 $3 $2 | xargs -P ${PAR:-8} -I{} bash -c "one {} $3"
cat $(ls $t/*.o | sort -V) >> $o
echo "wrong seeds $(grep -c '^seed.*WRONG' $o), crashed $(grep -c '^from' $o), asked $(awk '/^seeds/ {gsub(",",""); n += $4} END {print n}' $o)" >> $o; cut -c1-330 $o | tail -${N:-25}; rm -r $t
