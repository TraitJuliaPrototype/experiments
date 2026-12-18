#!/bin/bash
# FT-A3 (a): the merge candidate's suites on the stage's trees (julia wt/fta3a-julia, the library wt/fta3a-tw), each with
# a depot of its own over the workspace's (wt/fta3a-depot-suites):
#   tde      the ODE port's suite (Pkg.test) in wt/fta3a-tde, a worktree of TraitDifferentialEquations 21797a5 whose
#            Project.toml names ../fta3a-tw (not committed)
#   forks    forks/scripts/check_session.sh with env-forks (the library at wt/fta3a-tw)
#   nd       NetworkDynamics' subset (ndport/scripts/r3_nd_tests.jl) with env-nd
#   mbuilds  the four demonstrators' programs trimmed (m-builds.sh), each binary's output against a session's
#     tools-local/onnode.sh -c 16 -t 4:00:00 -- bash <this> <label> [steps…]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
label=$1; shift
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
T=${JT:-wt/fta3a-julia}; J=$R/$T/julia; DEP=$R/wt/fta3a-depot-suites; mkdir -p $DEP
S=$H/logs/suites-$label.log
note() { echo "$*" | tee -a "$S"; }
rev() { git -C "$R/$1" log -1 --format=%h; }
note "# suites $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(rev $T) wt/fta3a-tw $(rev wt/fta3a-tw) TDE $(rev wt/fta3a-tde) forks $(rev forks) ndport $(rev ndport)"
for st in ${@:-tde forks nd mbuilds}; do
  t0=$(date +%s)
  case $st in
    tde) (cd $R/wt/fta3a-tde && JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=. -e 'using Pkg; Pkg.test()') > $H/logs/tde-$label.log 2>&1
         note "tde | exit $? | $(grep -E 'tests passed|Some tests did not pass|Testing .* tests passed' $H/logs/tde-$label.log | tail -1)" ;;
    forks) JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: bash $R/forks/scripts/check_session.sh $J $H/env-forks > $H/logs/forks-$label.log 2>&1
           note "forks | $(tail -1 $H/logs/forks-$label.log)" ;;
    nd) JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $J --startup-file=no --threads=2 --project=$H/env-nd $R/ndport/scripts/r3_nd_tests.jl > $H/logs/nd-$label.log 2>&1
        note "nd | exit $? | $(grep -E '^Test Summary|Pass|Fail|Error' $H/logs/nd-$label.log | tr '\n' ' ' | cut -c1-400)" ;;
    mbuilds) bash $H/m-builds.sh $label > /dev/null 2>&1
             note "mbuilds | $(grep -v '^#' $H/logs/m-builds-$label.log | tr '\n' ' ')" ;;
  esac
  note "  ($st: $(( $(date +%s) - t0 )) s, load $(cut -d' ' -f1-3 /proc/loadavg))"
done
