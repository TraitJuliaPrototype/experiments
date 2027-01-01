#!/bin/bash
# A probe over the demonstration (project work, in a folder with its files), its output to logs/<probe>-<arm>.log      tools-local/onnode.sh -c 16 -m 60G -t 1:30:00 -- bash <this> <probe>.jl
source "$(dirname "$0")/common.sh"; f=$1; shift; export STAGE=$R/wt/result-exp/implementation/result JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}; T=$(mktemp -d); cp $ROOT/work/*.csv $T; cd $T
{ header; $J "$@" --project=$ROOT/work $D/$f 2>&1 < /dev/null | grep -v '^\[ Info\|^[┌│└]\|^ *$\|dependenc'; echo "exit $?"; } | tee $L/$(basename $f .jl)-$A${LOG:+-$LOG}.log; rm -rf $T
