#!/bin/bash
# agree.jl in parts side by side: logs/agree-<seed>.log (the counts of all parts, and the first programs of each kind that does not fit). First: formal.sh lake.
#   tools-local/onnode.sh -c 24 -m 100G -t 1:00:00 -- bash <this> <seed> <parts> <programs in a part>
source "$(dirname "$0")/common.sh"; F=$(realpath $H/../../formal); O=$S/agree-$1; rm -rf $O; mkdir -p $O; export seed=$1 k=$3 O J H LIB; BIN=$F/.lake/build/bin/compare; export BIN
$J --project=$LIB -e 'using TraitWorld'
seq 0 $(($2 - 1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c '$J --project=$LIB $H/agree.jl $BIN $seed $(({} * k)) $((({} + 1) * k)) > $O/{}.out 2> $O/{}.err'
{ header; echo "seed $1, $2 parts of $3 programs; parts done: $(grep -l ^DONE $O/*.out | wc -l)"
  cat $O/*.out | awk -F'\t' '$1=="COUNT"{n[$3]+=$2} END{for(k in n) print n[k] "\t" k}' | sort -k2
  awk -F'\t' '$1=="SHOW"{on=(s[$2]++<6)} on{print} $1=="END"{on=0}' $O/*.out; } > $H/logs/agree-$seed.log
head -40 $H/logs/agree-$seed.log
