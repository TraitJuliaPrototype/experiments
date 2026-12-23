#!/bin/bash
# from ../s475/many.sh, on this directory's trees and depots; the log has the probes' lines that are not clean, and the sums
# one probe over many seeds, K processes side by side, on one or more builds (from ../m368-review/run.sh). The probes are the
# earlier stages': dispatch, types (E-850, E-851; ../m368-review/prog), fuzz357, fuzz368 (../w352-review, ../m368; seconds for a count).
#     tools-local/onnode.sh -c 32 -m 110G -t 0:50:00 -- bash <this> <probe> <first seed> <per process> <processes> <build>...
# Log: logs/<probe>-<build>.log
source "$(dirname "$0")/env.sh"; P=$1; F=$2; N=$3; K=$4; shift 4
case $P in dispatch|types) PR=$H/../m368-review/prog/$P.jl ;; fuzz368) PR=$H/../m368/prog/$P.jl ;; fuzz357) PR=$H/../w352-review/prog/$P.jl ;; esac
[[ $P = fuzz* ]] && S=1 || S=$N
for b in "$@"; do use $b; ln -sfn $H/../m368/prog/pkgs/MD $DEP/pkgs/MD; ln -sfn $H/../w352-review/prog/pkgs/RP $DEP/pkgs/RP; L=$H/logs/$P-$b.log
  $J --startup-file=no -e 'using MD, RP' > /dev/null 2>&1
  export J DEP P PR F N S TL
  seq 0 $((K - 1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c 'timeout -k 5 ${TL:-900} nice -n 10 $J --startup-file=no --depwarn=no $PR $((F + {} * S)) $N > $DEP/out/$P-{}.raw 2>$DEP/out/$P-{}.err || echo "EXIT $? process {}: $(tail -1 $DEP/out/$P-{}.err | cut -c1-200)" >> $DEP/out/$P-{}.raw'
  { echo "# $P seeds $F, $N each, $K processes | $(head_ $b)"; for k in $(seq 0 $((K - 1))); do cut -c1-1500 $DEP/out/$P-$k.raw; done; } > $L
  if [ $S = 1 ]; then echo "# sums: calls $(grep -E "^fuzz[0-9]*: seed.*calls" $L | sed 's/.* \([0-9]*\) calls.*/\1/' | paste -sd+ | bc), mismatches $(grep -E "^fuzz[0-9]*: seed.*mismatches" $L | sed 's/.*mismatches \([0-9]*\).*/\1/' | paste -sd+ | bc), exits not 0: $(grep -c ^EXIT $L)" >> $L
  else echo "# sums: $(grep "^$P:" $L | sed 's/.*errors/errors/' | tr ' ' '\n' | paste - - | awk '{s[$1]+=$2} END{for(k in s) printf "%s %d  ", k, s[k]}'), exits not 0: $(grep -c ^EXIT $L)" >> $L; fi; echo "$b: $(tail -1 $L)"
done
