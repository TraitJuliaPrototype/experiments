#!/bin/bash
# j.sh <log> [julia arguments]: the stage's julia in the arm STAGE, ENGINE, in the session's project (or PROJ), its log in logs/
#     [STAGE=base] [ENGINE=on] tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash wt/whole-exp/implementation/whole/j.sh <log> …
source "$(dirname "$0")/common.sh"; l=$1; shift; export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}
{ header; $J --project=${PROJ:-$WORK} "$@" 2>&1; echo "exit $?"; } > $AH/logs/$l-$ARM.log; tail -n ${TAIL:-30} $AH/logs/$l-$ARM.log | cut -c1-${CUT:-300}
