#!/bin/bash
# FT-S2: the suites on the stage's trees (julia wt/fts2-julia, the library wt/fts2-tw), each with a depot of its own over
# the workspace's (wt/fts2-depot-suites), so that no image of the heads is evicted:
#   tde      the ODE port's suite (Pkg.test) in wt/fts2-tde, a worktree of TraitDifferentialEquations whose manifest
#            names wt/fts2-tw
#   forks    forks/scripts/check_session.sh with env-forks (env_forks with the library at wt/fts2-tw)
#   mbuilds  the four demonstrators' programs trimmed (../w158/m-builds.sh's steps) with env-demo (w156's env_demo with
#            the library at wt/fts2-tw), each binary's output against a session's
#     tools-local/onnode.sh -c 16 -t 4:00:00 -- bash experiments/implementation/fts2/suites.sh <label> [steps…]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; shift
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
T=wt/fts2-julia; J=$R/$T/julia; DEP=$R/wt/fts2-depot-suites; mkdir -p $DEP
S=$H/logs/suites-$label.log
note() { echo "$*" | tee -a "$S"; }
rev() { git -C "$R/$1" log -1 --format=%h; }
note "# suites $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(rev $T) wt/fts2-tw $(rev wt/fts2-tw) TDE $(rev wt/fts2-tde) forks $(rev forks)"
for st in ${@:-tde forks mbuilds}; do
  t0=$(date +%s)
  case $st in
    tde) (cd $R/wt/fts2-tde && JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=. -e 'using Pkg; Pkg.test()') > $H/logs/tde-$label.log 2>&1
         note "tde | exit $? | $(grep -E 'tests passed|Some tests did not pass|Testing .* tests passed' $H/logs/tde-$label.log | tail -1)" ;;
    forks) JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: bash $R/forks/scripts/check_session.sh $J $H/env-forks > $H/logs/forks-$label.log 2>&1
           note "forks | $(tail -1 $H/logs/forks-$label.log)" ;;
    mbuilds) JULIA_DEPOT_PATH=$R/wt/fts2-depot-mbuilds:$R/.julia-depot: bash $H/m-builds.sh $label > /dev/null 2>&1
             note "mbuilds | $(grep -v '^#' $H/logs/m-builds-$label.log | tr '\n' ' ')" ;;
  esac
  note "  ($st: $(( $(date +%s) - t0 )) s, load $(cut -d' ' -f1-3 /proc/loadavg))"
done
