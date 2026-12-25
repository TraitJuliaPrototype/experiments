#!/bin/bash
# the sweep in a session.   A=base|stage tools-local/onnode.sh -c 32 -m 100G -- sweep.sh [first last]
source "$(dirname "$0")/common.sh"; cd $H; L=$H/logs/sweep-$A${LABEL:+-$LABEL}.log; $J -e 'using TraitWorld' > /dev/null 2>&1
{ header; python3 sweep.py "$J" ${SLURM_CPUS_PER_TASK:-4} 20 "$@"; } > $L 2>&1; head -1 $L; tail -5 $L | cut -c1-1500
