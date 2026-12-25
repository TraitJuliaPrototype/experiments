#!/bin/bash
# sessions.sh (part C): the target session and upstream's session (CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5: ../arch/dossier/session-plain.jl)
# at a real prompt, in the product setting and under `all`, by turns, N of each after two that are not counted. The packages' images are written
# before, for each setting.   [S="target upstream"] [N=5] tools-local/onnode.sh -c 16 -m 80G -t 4:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); D=$H/../arch/dossier; N=${N:-5}; STAGE=${STAGE:-stage}; export TMPX=/p/projects/coen/julia-trait-bound/wt/price-tmp/sessions${LABEL:+-$LABEL}
run() { ( v=$1; F=; export A=${v%-all}; [ $v != $A ] && F=--compile-by-facts=all; source $H/common.sh; case $2 in target) S=$D/session-next.jl; W=$WORK ;; upstream) S=$D/session-plain.jl; W=$R/wt/price-tmp/work-up-$A; export JULIA_DEPOT_PATH=$R/wt/price-depot/$A-up:$R/wt/ux1-depot-plain:$R/.julia-depot:; esac
  [ $2 = upstream ] && [ ! -e $W/Manifest.toml ] && { mkdir -p $W; cp $R/wt/ux1-root/work-plain/*.{toml,csv} $W/; }
  w=$TMPX/$v-$2; mkdir -p $w; cp $W/*.csv $w/; cd $w; rm -f $3.trace
  if [ $3 = pre ]; then export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}; $J $F --project=$W -e 'using Pkg; Pkg.precompile()' > pre.log 2>&1; tail -1 pre.log; else
  python3 $D/prompt.py --log $3.txt --tsv $3.tsv --trace $3.trace $S -- $J $F --project=$W --banner=no --history-file=no --trace-compile=$3.trace --trace-compile-timing > /dev/null 2> $3.err; fi ); }
for s in ${S:-target upstream}; do L=$H/logs/sessions-$s${LABEL:+-$LABEL}.log
{ ( export A=$STAGE; source $H/common.sh; header ); a=$STAGE b=$STAGE-all; for v in $a $b; do for i in pre warm1 warm2; do run $v $s $i; done; done
for i in $(seq 1 $N); do o="$a $b"; [ $((i % 2)) = 0 ] && o="$b $a"; for v in $o; do run $v $s $i; done; done
python3 $H/pairs.py $a $b $N $TMPX $s; cat /proc/loadavg; } > $L 2>&1; done
