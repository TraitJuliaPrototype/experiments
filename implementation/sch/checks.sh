#!/bin/bash
# checks.sh report|mbuilds: TraitReport's check, and the four demonstrators' builds, with this stage's ports
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch; X=$R/wt/sch-root
export TW_ROOT=$X TMPDIR=$R/wt/sch-tmp JULIA_DEPOT_PATH=$R/wt/sch-depot-main:$R/.julia-depot JULIA_PKG_OFFLINE=true
case $1 in
  report) { hostname; JULIA=$R/wt/ops-julia2/julia LOCK=$TMPDIR/check.lock bash $X/TraitReport/scripts/check.sh; echo "exit $?"; } > $H/logs/report.log 2>&1; cat $H/logs/report.log ;;
  mbuilds) rm -rf $R/wt/sch-tmp/mb; bash $X/experiments/tools/oracles/mbuilds.sh $X/wt/ops-julia2 $R/wt/sch-tmp/mb $R/wt/sch-depot-mb; cp $R/wt/sch-tmp/mb/mbuilds.txt $H/logs/; cat $H/logs/mbuilds.txt ;;
esac
