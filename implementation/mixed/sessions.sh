#!/bin/bash
# sessions.sh: the target session and upstream's session at a real prompt (../price/sessions.sh) in three settings by turns: product, `all`,
# and "mixed" (mixed.jl). N of each after two that are not counted.   S=target tools-local/onnode.sh -c 16 -m 80G -t 3:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); P=$H/../price; D=$P/../arch/dossier; N=${N:-5}; s=${S:-target}; TMPX=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp/mixed; ARMS=(product all mixed)
run() { ( v=$1; F=; export A=stage; [ $v != product ] && F=--compile-by-facts=all; [ $v = mixed ] && F="$F -i -L $H/mixed.jl"; source $P/common.sh
  case $s in target) I=$D/session-next.jl; W=$WORK ;; upstream) I=$D/session-plain.jl; W=$R/wt/price-tmp/work-up-$A; export JULIA_DEPOT_PATH=$R/wt/price-depot/$A-up:$R/wt/ux1-depot-plain:$R/.julia-depot: ;; esac
  w=$TMPX/$v-$s; mkdir -p $w; cp $W/*.csv $w/; cd $w; rm -f $2.trace
  python3 $D/prompt.py --log $2.txt --tsv $2.tsv --trace $2.trace $I -- $J $F --project=$W --banner=no --history-file=no --trace-compile=$2.trace --trace-compile-timing > /dev/null 2> $2.err ); }
{ ( export A=stage; source $P/common.sh; header ); for v in ${ARMS[@]}; do run $v warm1; run $v warm2; done
for i in $(seq 1 $N); do for k in 0 1 2; do run ${ARMS[$(((k + i) % 3))]} $i; done; done
python3 $P/pairs.py product all $N $TMPX $s; python3 $P/pairs.py product mixed $N $TMPX $s; cat /proc/loadavg; } > $H/logs/sessions-$s.log 2>&1
