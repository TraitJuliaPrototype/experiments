#!/bin/bash
# programs.jl on one arm, in N processes: the scratch folder's programs-<arm>.tsv; `programs.py <before> <after>` of the two is logs/programs.log
#   [A=base] [TO=<file>] tools-local/onnode.sh -c 10 -m 50G -t 0:40:00 -- bash <this>
source "$(dirname "$0")/common.sh"; N=${N:-10}; O=$S/programs-$A-${SLURM_JOB_ID:-0}; mkdir -p $O; $J --project=$LIB -e 'using TraitWorld'
for i in $(seq 0 $((N - 1))); do $J --project=$LIB $I/noread/programs.jl $i $N > $O/$i.tsv 2> $O/$i.err || tail -n 3 $O/$i.err & done; wait
{ header; cat $O/*.tsv | sort -n; } > ${TO:-$S/programs-$A.tsv}; rm -r $O
