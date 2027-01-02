#!/bin/bash
# The comparison in parts side by side, restartable: a part that is done is not run again.
#     tools-local/onnode.sh -c 24 -t 1:00:00 -- <this> <name> <seed> <parts> <programs in a part>      KEEP=3: how many of a kind are made small
# logs/<name>.log: the counts of all parts, and the smallest program of each kind of disagreement.
F=$(cd "$(dirname "$0")" && pwd); source $F/env.sh; source $F/build/common.sh; H=$F; n=$1; seed=$2; p=$3; k=$4
O=$FORMAL_TMP/runs/$n; mkdir -p $O/claims $H/logs; cp $H/.lake/build/bin/compare $O/compare; cp $H/build/compare.jl $O/compare.jl; export CLAIMS=$O/claims J
{ header; echo "seed $seed, $p parts of $k programs; source $(git -C $H rev-parse --short HEAD)$(git -C $H diff --quiet HEAD -- . || echo +dirty)"; } > $O/head
export JULIA_NUM_THREADS=1 O seed k
seq 0 $((p-1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c '[ -e $O/{}.done ] || { $J $O/compare.jl $O/compare $seed $(({} * k)) $((({} + 1) * k)) > $O/{}.out 2> $O/{}.err; grep -q ^DONE $O/{}.out && touch $O/{}.done; }'
python3 $H/collect-compare.py $O > $H/logs/$n.log
