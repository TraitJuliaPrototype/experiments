#!/bin/bash
# relate.jl, a process per program.   A=base|stage tools-local/onnode.sh -c 16 -- relate.sh
source "$(dirname "$0")/common.sh"; cd $H; L=$H/logs/relate-$A${LABEL:+-$LABEL}.log; t=$(mktemp -d -p $TMPDIR); $J -e 'using TraitWorld' > $t/pre 2>&1; N=$(( 9*6*2 ))
seq 1 $N | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c "timeout 300 $J relate.jl {} > $t/{} 2>/dev/null; c=\$?; [ \$c = 0 ] || { echo \"exit \$c   WRONG\" >> $t/{}; }" 2> /dev/null
{ header; for i in $(seq 1 $N); do cat $t/$i; done; echo "programs $N, wrong $(cat $t/[0-9]* | grep -c WRONG), of them ended by a signal $(cat $t/[0-9]* | grep -c '^.*exit 1[0-9][0-9]')"; } > $L; cat $L
