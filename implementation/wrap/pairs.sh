#!/bin/bash
# probes/pairs.jl: `typejoin` of every pair of Base's types on v1.13.2 and the arms: logs/pairs.log.   tools-local/onnode.sh -c 4 -m 40G -t 0:30:00 -- bash <this> [arm …]
H=$(cd "$(dirname "$0")" && pwd); as="plain ${*:-base wrap}"; A=plain; source $H/common.sh; T=$(mktemp -d -p $TMPDIR); p=$H/probes/pairs.jl
for a in $as; do ( A=$a; source $H/common.sh; $J $p names $T/n-$a ); done
cp $T/n-plain $T/n; sort -o $T/n $T/n; for a in $as; do comm -12 $T/n <(sort $T/n-$a) > $T/m; mv $T/m $T/n; done
for a in $as; do ( A=$a; source $H/common.sh; { header; $J $p joins $T/n $T/j-$a; } > $T/l-$a 2>&1 ) & done; wait
for a in $as; do cat $T/l-$a; [ $a = plain ] || $J $p compare $T/n $T/j-plain $T/j-$a; done > $H/logs/pairs.log 2>&1; rm -rf $T; cat $H/logs/pairs.log
