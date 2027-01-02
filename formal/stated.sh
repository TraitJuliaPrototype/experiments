#!/bin/bash
# The search of `StatedSearch.lean` in parts side by side, restartable, as `search.sh`.
#     tools-local/onnode.sh -c 40 -t 1:00:00 -- <this> <name> <parts> <size of f> <size before it> <size after it> <options> [family] [helper] [later] [plain] [types]
# logs/<name>.log: the counts of all parts, and the smallest programs of each sort.
H=$(cd "$(dirname "$0")" && pwd); source $H/env.sh; n=$1; p=$2; shift 2
O=$FORMAL_TMP/runs/$n; mkdir -p $O $H/logs; [ -e $O/stated ] || cp $H/.lake/build/bin/stated $O/stated; export O
echo "$(date -Is) $(hostname) stated $* in $p parts, source $(git -C $H rev-parse --short HEAD)$(git -C $H diff --quiet HEAD -- . || echo +dirty)" > $O/head
seq 0 $((p-1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c '[ -e $O/{}.done ] || { $O/stated {} '"$p $*"' > $O/{}.out 2> $O/{}.err && touch $O/{}.done; }'
python3 $H/collect-stated.py $O $p > $H/logs/$n.log
