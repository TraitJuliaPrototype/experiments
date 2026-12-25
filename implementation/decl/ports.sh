#!/bin/bash
# decl: the ports' own tests with this stage's julia, library and ports (Pkg writes the root's links into Project.toml: undone); logs/ports-<label>.log
#     tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- bash <this> <label> <package…>
export SETTING=${SETTING:-off}; source "$(dirname "$0")/common.sh"; l=$1; shift; export JULIA_NUM_PRECOMPILE_TASKS=8 JULIA_DEPOT_PATH=$DB/ports:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; unset JULIA_PKG_PRECOMPILE_AUTO
{ header; for p in "$@"; do P=$W/decl-root/$p; echo "== $p $(git -C $P rev-parse --short HEAD)"; $J --project=$P -e 'using Pkg; Pkg.test()' 2>&1; echo "$p: exit $?"; git -C $P checkout -q -- Project.toml; done; } > $AH/logs/ports-$l.log 2>&1
grep "^Test Summary\|: exit\|^node\|Error in testset\| tests passed" -A1 $AH/logs/ports-$l.log | cut -c1-200 | tail -60
