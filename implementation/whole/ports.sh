#!/bin/bash
# the ports' own tests in the arm STAGE (Pkg writes the root's links into Project.toml: undone); logs/ports-<package>-<arm>.log
#     [STAGE=base] tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- bash <this> <package…>
# (Pkg carries the preferences of the load path into its sandbox: ENGINE=on holds there)
source "$(dirname "$0")/common.sh"; export JULIA_NUM_PRECOMPILE_TASKS=8; unset JULIA_PKG_PRECOMPILE_AUTO
for p in "$@"; do P=$ROOT/$p; l=$AH/logs/ports-$p-$ARM.log
  { header; echo "== $p $(git -C $P rev-parse --short HEAD)"
    JULIA_DEPOT_PATH=$W/whole-depot/ports-$ARM:$R/.julia-depot: $J --project=$P -e 'using Pkg; Pkg.test()' 2>&1; echo "$p: exit $?"; } > $l
  git -C $P checkout -q -- Project.toml
  grep "^Test Summary\|: exit\|Error in testset\| tests passed" -A1 $l | cut -c1-200 | tail -40
done
