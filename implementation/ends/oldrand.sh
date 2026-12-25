#!/bin/bash
# the random-program tests of m510 (../m510/rand.jl) and of its review (../m510-review/fuzz.jl), a process per seed.   A=base|stage tools-local/onnode.sh -c 32 -m 120G -t 2:00:00 -- oldrand.sh [seeds] [steps]
source "$(dirname "$0")/common.sh"; n=${1:-200}; s=${2:-40}; $J -e 'using TraitWorld' > /dev/null 2>&1
for p in m510/rand m510-review/fuzz; do t=$(mktemp -d -p $TMPDIR); L=$H/logs/old-$(basename $p)-$A.log; cd $H/../$(dirname $p)
  seq 1 $n | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c "timeout -k 5 900 $J $(basename $p).jl {} $s > $t/{} 2>&1; r=\$?; [ \$r = 0 ] || echo \"seed {} exit \$r CRASH WRONG\" >> $t/{}"
  { header; for i in $(seq 1 $n); do grep -a '^seed' $t/$i | tail -1 | cut -c1-300; done; echo "$p: seeds $n, steps $s, right $(cat $t/* | grep -aE '^seed.*right$' | sort -u | wc -l), wrong $(cat $t/* | grep -aE '^seed.*WRONG$' | sort -u | wc -l)"; } > $L; tail -1 $L; grep -a WRONG $L | head -5; done
