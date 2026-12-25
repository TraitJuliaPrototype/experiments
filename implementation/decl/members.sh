#!/bin/bash
# decl: members.jl over an environment's packages; logs/members-<label>.log.   tools-local/onnode.sh -c 8 -m 60G -t 1:30:00 -- env JT=… LIB=… bash <this> <label> <env relative to implementation/> <package…>
source "$(dirname "$0")/common.sh"; l=$1; E=$W/decl-tmp/env-$l; shift; rm -rf $E; mkdir -p $E; python3 $AH/../ops/mkenv.py $E $LIB $1 || exit 1; shift
sed -i "s#$R/\(TraitTables\|TraitCSV\|TraitMakie\|TraitDifferentialEquations\|TraitReport\)#$W/decl-root/\1#" $E/Project.toml $E/Manifest.toml
export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}; o=$AH/logs/members-$l.log
{ header; $J --project=$E $AH/members.jl "$@"; echo "exit $?"; } > $o 2>&1; grep -c "^AT" $o; grep "^DECL\|^exit\|^NOTLOADED\|ERROR" $o | cut -c1-330
