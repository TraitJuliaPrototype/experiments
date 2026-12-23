#!/bin/bash
# the earlier reviews' random programs on this build, with the report and without it: dispatch (../m368-review), fuzz357
# (../w352-review). They define many methods at traits, unions among them.
#     tools-local/onnode.sh -c 16 -m 60G -t 0:50:00 -- bash <this> <probe> <first seed> <per process> <processes> <library>...
source "$(dirname "$0")/env.sh"; P=$1; F=$2; N=$3; K=$4; shift 4
case $P in dispatch|types) PR=$H/../m368-review/prog/$P.jl; S=$N ;; fuzz368) PR=$H/../m368/prog/$P.jl; S=1 ;; fuzz357) PR=$H/../w352-review/prog/$P.jl; S=1 ;; esac
for b in "$@"; do use $b; ln -sfn $H/../m368/prog/pkgs/MD $DEP/pkgs/MD; ln -sfn $H/../w352-review/prog/pkgs/RP $DEP/pkgs/RP; L=$H/logs/$P-$b.log
  $J --startup-file=no -e 'using MD, RP' > /dev/null 2>&1; export J DEP P PR F N S
  seq 0 $((K - 1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c 'timeout -k 5 1200 $J --startup-file=no --depwarn=no $PR $((F + {} * S)) $N > $DEP/out/$P-{}.raw 2>$DEP/out/$P-{}.err || echo "EXIT $? process {}: $(tail -1 $DEP/out/$P-{}.err | cut -c1-200)" >> $DEP/out/$P-{}.raw'
  { echo "# $P seeds $F, $N each, $K processes | $(head_ $b)"; for k in $(seq 0 $((K - 1))); do grep "^$P\|^fuzz\|^EXIT\|WRONG\|MISMATCH" $DEP/out/$P-$k.raw | cut -c1-300; done
    echo "# the report's messages: $(cat $DEP/out/$P-*.err | grep -c 'would decide it')"; } > $L; tail -n 4 $L; done
