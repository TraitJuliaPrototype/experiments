#!/bin/bash
# every.jl on one arm, in N processes: the scratch folder's every-<arm>.tsv; `every.py <before> <after>` of the two is logs/every.log
#   [A=base] [PRE=<rows declared first>] tools-local/onnode.sh -c 24 -m 120G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; N=${N:-24}; O=$S/every-$A-${SLURM_JOB_ID:-0}; mkdir -p $O; LC=$O/lib; cp -r $LIB/. $LC/ 2> /dev/null || { mkdir -p $LC; cp -r $LIB/. $LC/; }
$J --project=$LC -e 'using TraitWorld'
export H O LC A PRE N; seq 0 $((N - 1)) | xargs -P $N -I{} bash -c 'source $H/common.sh; ulimit -c 0; timeout 1500 $J ${PRE:+-L $PRE} --project=$LC -t 1 $H/every.jl {} $N > $O/{}.tsv 2> $O/{}.err || echo "shard {}: $(tail -n 1 $O/{}.err | cut -c1-200)"'
{ header; cat $O/[0-9]*.tsv | sort; } > ${TO:-$S/every-$A.tsv}; rm -rf $LC
