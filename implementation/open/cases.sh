#!/bin/bash
# the review's programs (review/<p>.txt, each a small package; review/cases.jl) on one arm, all files side by side:   [A=merged|open] [P="key p1 …"] tools-local/onnode.sh -c 32 -m 180G -t 1:00:00 -- bash <this>
#   logs/cases-<arm>/<p>.log; the last line of each: its wrong passes and its programs
source "$(dirname "$0")/common.sh"; O=${OUT:-$H/logs/cases-$A}; mkdir -p $O; $J --project=$LIB -e 'using TraitWorld'; header > $O/head
one() { p=$1 N=$2 D=$(mktemp -d $TMPDIR/cases.XXXX); for i in $(seq 0 $((N - 1))); do $J --depwarn=no --project=$LIB $H/review/cases.jl $H/review/$p.txt $i $N > $D/$i 2>&1; echo "$i exit $?" >> $D/exits; done
  { cat $O/head; cat $(seq -f "$D/%g" 0 $((N - 1))) | grep -v "^WARNING\|^  Julia 1.12\|^  !!!\|^Hint: Add\|^To make this"; echo "exits: $(tr '\n' ';' < $D/exits)"; echo "wrong passes: $(grep -ch "= WRONG PASS" $D/[0-9]* | paste -sd+ | bc), programs: $(cat $D/[0-9]* | grep -c '^## ')"; } > $O/$p.log; rm -r $D; }
export -f one; export O J LIB H TMPDIR
for p in ${P:-key p1 p2 p3 p4 p5 p6 p7 p8 p9 p10 p11 p12}; do echo $p; done | xargs -P ${SLURM_CPUS_PER_TASK:-8} -I{} bash -c 'one {} 1'
for p in ${P:-key p1 p2 p3 p4 p5 p6 p7 p8 p9 p10 p11 p12}; do echo "$p $(tail -n 1 $O/$p.log)"; done | tee $O/counts; python3 -I $H/review/odd.py $O/*.log > $O/odd
