#!/bin/bash
# m305 (W-196, E-628), from ../w194 (W-194, E-623): the suites on a julia tree (JT, default wt/m305-julia) with the
# workspace's TraitWorld (unified 929d206), each with a depot of its own over the workspace's (wt/m305-depot-suites):
#   tde      the ODE port's suite (Pkg.test) in wt/m305-tde, a worktree of TraitDifferentialEquations 21797a5 whose
#            Project.toml names ../../TraitWorld (not committed)
#   forks    forks/scripts/check_session.sh with env-forks
#   nd       NetworkDynamics' subset (ndport/scripts/r3_nd_tests.jl) with env-nd (two known failures)
#     tools-local/onnode.sh -c 16 -m 64G -t 4:00:00 -- bash <this> <label> [tde forks nd]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
label=$1; shift
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
# the member checks each process ran, at its exit (E-628): summed per suite by counts.sh
export JULIA_MEMBER_CHECKS_REPORT=1
T=${JT:-wt/m305-julia}; J=$R/$T/julia; DEP=$R/wt/m305-depot-suites; mkdir -p $DEP
S=$H/logs/suites-$label.log
note() { echo "$*" | tee -a "$S"; }
rev() { git -C "$R/$1" log -1 --format=%h; }
note "# suites $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T (built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null)) TraitWorld $(rev TraitWorld) TDE $(rev wt/m305-tde) forks $(rev forks) ndport $(rev ndport)"
for st in ${@:-tde forks nd}; do
  t0=$(date +%s)
  case $st in
    tde) (cd $R/wt/m305-tde && JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=. -e 'using Pkg; Pkg.test()') > $H/logs/tde-$label.log 2>&1
         note "tde | exit $? | $(grep -E 'tests passed|Some tests did not pass|Testing .* tests passed' $H/logs/tde-$label.log | tail -1)" ;;
    forks) JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: bash $R/forks/scripts/check_session.sh $J $H/../w194/env-forks > $H/logs/forks-$label.log 2>&1
           note "forks | $(tail -1 $H/logs/forks-$label.log)" ;;
    nd) JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $J --startup-file=no --threads=2 --project=$H/../w194/env-nd $R/ndport/scripts/r3_nd_tests.jl > $H/logs/nd-$label.log 2>&1
        note "nd | exit $? | $(grep -E '^Test Summary|Pass|Fail|Error' $H/logs/nd-$label.log | tr '\n' ' ' | cut -c1-400)" ;;
  esac
  note "  ($st: $(( $(date +%s) - t0 )) s, load $(cut -d' ' -f1-3 /proc/loadavg)) $(bash $H/counts.sh $H/logs/$st-$label.log)"
done
