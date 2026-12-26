#!/bin/bash
# sessions.sh: upstream's session and the target session at a real prompt under `all`, before (0b4faef7e2, wt/price-julia) and after (fb7cd8f45d, wt/price-lab:
# stage edge and the repaired type joins), by turns.   S=upstream tools-local/onnode.sh -c 16 -m 80G -t 1:00:00 -- bash <this>
D0=$(cd "$(dirname "$0")" && pwd); P=$D0/../price; D=$P/../arch/dossier; N=${N:-5}; s=${S:-upstream}; X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp/fsess; ARMS=(stage price-lab)
run() { ( export A=$1; source $P/common.sh
  case $s in target) I=$D/session-next.jl; W=$WORK; export JULIA_DEPOT_PATH=$X/depot-$s-$A:$JULIA_DEPOT_PATH ;;
  upstream) I=$D/session-plain.jl; W=$X/work-up-$A; mkdir -p $W; [ -e $W/Project.toml ] || cp -r $R/wt/price-tmp/work-up-stage/. $W/; export JULIA_DEPOT_PATH=$X/depot-$s-$A:$R/wt/price-depot/stage-up:$R/wt/ux1-depot-plain:$R/.julia-depot: ;; esac
  w=$X/$A-$s; mkdir -p $w; cp $W/*.csv $w/; cd $w; rm -f $2.trace
  python3 $D/prompt.py --log $2.txt --tsv $2.tsv --trace $2.trace $I -- $J --compile-by-facts=all --project=$W --banner=no --history-file=no --trace-compile=$2.trace --trace-compile-timing > /dev/null 2> $2.err ); }
{ ( export A=price-lab; source $P/common.sh; header ); for v in ${ARMS[@]}; do ( run $v warm1; run $v warm2 ) & done; wait
for i in $(seq 1 $N); do for k in 0 1; do run ${ARMS[$(((k + i) % 2))]} $i; done; done
python3 $P/pairs.py stage price-lab $N $X $s; cat /proc/loadavg; } > $D0/logs/sessions-$s.log 2>&1
