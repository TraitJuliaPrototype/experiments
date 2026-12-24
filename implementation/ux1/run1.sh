#!/bin/bash
# run1.sh <label> <script> [args]: a script on the build in the user's environment (SET as run.sh)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/ux1-exp/implementation/ux1; label=$1 file=$H/$2; shift 2
SET=${SET:-off}; J=${JULIA:-$R/wt/ops-julia2/julia}; W=${WORK:-$R/wt/ux1-root/work}; [ "$SET" = on ] && W=${WORK:-$R/wt/ux1-root/work-on}
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/ux1-depot-$SET:$R/.julia-depot} JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/ux1-tmp; cd $W
$J --startup-file=no --project=. ${JLOPT:-} "$file" "$@" > $H/logs/$label.log 2>&1; echo "exit $?" >> $H/logs/$label.log
