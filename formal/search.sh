#!/bin/bash
# The search in parts side by side, restartable: a part that is done is not run again.
#     tools-local/onnode.sh -c 30 -t 1:00:00 -- <this> <name> <parts> <size of f> <size before it> <size after it> [family] [helper] [later]
# logs/<name>.log: the counts of all parts, and per option the smallest programs against S4.
H=$(cd "$(dirname "$0")" && pwd); source $H/env.sh; n=$1; p=$2; shift 2
O=$FORMAL_TMP/runs/$n; mkdir -p $O $H/logs; cp $H/.lake/build/bin/search $O/search; export O
echo "$(date -Is) $(hostname) search $* in $p parts, source $(git -C $H rev-parse --short HEAD)$(git -C $H diff --quiet HEAD -- . || echo +dirty)" > $O/head
seq 0 $((p-1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c '[ -e $O/{}.done ] || { $O/search {} '"$p $*"' > $O/{}.out 2> $O/{}.err && touch $O/{}.done; }'
python3 $H/collect.py $O $p > $H/logs/$n.log
