#!/bin/bash
# ops: ended.jl on one library and julia, its environment made first.   [JT= LIB= PLAIN="A B" ENVT=ft6/env_demo] onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this> <label> <package…>
export SETTING=${SETTING:-off}; source "$(dirname "$0")/common.sh"; l=$1; shift; E=$R/wt/ops-work/env-plain-$(basename $JT)-$(basename $LIB); E=$E-$(basename ${ENVT:-ft3/env_lib}); python3 $H/mkenv.py $E $LIB ${ENVT:-ft3/env_lib}
export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}
{ header; $J --project=$E $H/ended.jl "$@"; echo "exit $?"; } > $LOGS/ended-$l.log 2>&1; grep "^PLAIN\|^LOAD\|^   BY\|^exit\|ERROR" $LOGS/ended-$l.log | cut -c1-260
