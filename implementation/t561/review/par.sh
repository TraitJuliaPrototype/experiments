#!/bin/bash
# t561r: a fuzz program over seeds.   TREE=... par.sh <program> <first> <last> <per process> [threads]
source "$(dirname "$0")/env.inc"; cd $H; o=$H/logs/$1-$2-$3-$ARM.log; header > $o; t=$(mktemp -d -p $R/wt/t561-depot/rv)
$J -e 'using TraitWorld' >> $o 2>&1
one() { timeout -k 5 ${LIM:-1500} $J ${5:-} $1.jl $2 $(($2 + $3 - 1)) > $4/$2.o 2> $4/$2.e; e=$?; [ $e = 0 ] || echo "from $2: exit $e WRONG $(grep -am1 -oE 'signal [0-9]+|ERROR.*|Unreachable.*' $4/$2.e | cut -c1-300)" >> $4/$2.o; }
export -f one
seq $2 $4 $3 | xargs -P ${PAR:-14} -I{} bash -c "one $1 {} $4 $t $5"
cat $(ls $t/*.o | sort -V) >> $o; tail -c 1500 $(ls $t/*.e | head -1) > $o.err
echo "TOTAL lines wrong $(grep -c 'WRONG' $o), exits $(grep -c '^from' $o)  $(awk '/^seeds/ {gsub(",",""); for(i=1;i<=NF;i++) if($i ~ /^[0-9]+$/) s[i]+=$i} END {for(i=1;i<=30;i++) if(i in s) printf "%s ", s[i]; print ""}' $o)" >> $o
rm -rf $t; cut -c1-520 $o | tail -${N:-30}
