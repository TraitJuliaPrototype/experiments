#!/bin/bash
# Every row of probes/instances.jl, a process each, on the base and the stage: logs/instances-<tree>.log.     tools-local/onnode.sh -c 16 -m 60G -t 0:40:00 -- bash <this> [base|tjoin ...]
H=$(cd "$(dirname "$0")" && pwd)
for a in ${@:-base tjoin}; do ( A=$a; source $H/common.sh; L=$H/logs/instances-$a.log; T=$S/inst-$a; rm -rf $T; mkdir -p $T; P=$H/probes/instances.jl
  header > $L; $J --project=$LIB $P > $T/rows 2>> $L; export J LIB P T
  one() { i=$1; r=$(sed -n "${i}p" $T/rows); timeout -s KILL 60 $J --project=$LIB $P "$r" > $T/$i.out 2>&1; c=$?; [ $c = 137 ] && printf '%-30s => DOES NOT END (60 s)\n' "$r" > $T/$i.out; [ $c = 0 ] || [ $c = 137 ] || echo "   exit $c" >> $T/$i.out; }
  export -f one; seq $(wc -l < $T/rows) | xargs -P 8 -I{} bash -c 'one {}'
  for i in $(seq $(wc -l < $T/rows)); do cat $T/$i.out; done >> $L; rm -rf $T; cat $L ); done
