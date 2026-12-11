#!/bin/bash
# FT-6b's merge (W-192): the round on the merged heads, julia-next (branch ft6b-merge, then next) and TraitWorld/
# (branch ft6b-merge, then unified). On a compute node:
#     tools-local/onnode.sh -c 32 -t 6:00:00 -- bash experiments/implementation/ft6b/merge.sh <label> [steps…]
# steps (default all, in this order): build n70 gates lib probes mbuilds tde forks; libeach (the library's files one by one). Restartable: name the steps left.
# Logs: logs/<step>-<label>.log here; the four programs in ../w158/logs/m-builds-<label>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; shift
STEPS=${@:-build n70 gates lib probes mbuilds tde forks}
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
J=$R/julia-next/julia
rev() { git -C "$R/$1" log -1 --format=%h; }
S=$H/logs/merge-$label.log
note() { echo "$*" | tee -a "$S"; }
note "# merge $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia-next $(rev julia-next) TraitWorld $(rev TraitWorld) TDE $(rev TraitDifferentialEquations) forks $(rev forks)"
for st in $STEPS; do
  t0=$(date +%s)
  case $st in
    build) (cd "$R" && tools-local/build.sh julia-next > /dev/null 2>&1); note "build | $(tail -1 $R/julia-next/tw-build.log)"
           grep -q "BUILD EXIT 0" $R/julia-next/tw-build.log || exit 1 ;;
    n70) JT=julia-next bash $H/n70repeat.sh $label gate 8 > /dev/null; JT=julia-next bash $H/n70repeat.sh $label closures 8 > /dev/null
         note "n70 | $(grep -E '^gate|^case|pass' $H/logs/n70-$label.log | tail -4 | tr '\n' ' ')" ;;
    gates) bash $R/experiments/implementation/gates/run_all.sh julia-next > $H/logs/gates-$label.log 2>&1
           note "gates | $(grep -E '^gates:|^stage gates:' $H/logs/gates-$label.log | tr '\n' ' ') | $(grep '^FAIL' $H/logs/gates-$label.log | tr '\n' ' ')" ;;
    lib) (cd $R/TraitWorld && nice -n 10 $J --startup-file=no --project=. test/runtests.jl) > $H/logs/libtests-$label.log 2>&1
         note "lib | exit $? | $(grep -c '^Test Summary' $H/logs/libtests-$label.log) testsets | $(grep -E 'Fail|Error' $H/logs/libtests-$label.log | head -3 | tr '\n' ' ' | cut -c1-300)" ;;
    probes) JT=julia-next JULIA_SESSION_STORE=0 bash $H/probes.sh $label show_default atexit errmsg caught_typed sync > /dev/null 2>&1
            note "probes | $(grep '^##' $H/logs/probe-$label.log | tr '\n' ' ' | cut -c1-600)" ;;
    mbuilds) bash $R/experiments/implementation/w158/m-builds.sh $label > /dev/null 2>&1
             note "mbuilds | $(tail -4 $R/experiments/implementation/w158/logs/m-builds-$label.log | tr '\n' ' ')" ;;
    tde) (cd $R/TraitDifferentialEquations && nice -n 10 $J --startup-file=no --project=. -e 'using Pkg; Pkg.test()') > $H/logs/tde-$label.log 2>&1
         note "tde | exit $? | $(grep -E 'tests passed|Some tests did not pass|Testing .* tests passed' $H/logs/tde-$label.log | tail -1)" ;;
    libeach) bash $H/libeach.sh $label > /dev/null 2>&1
             note "libeach | $(grep '^files:' $H/logs/libeach-$label.log) | $(grep '^FAIL' $H/logs/libeach-$label.log | tr '\n' ' ')" ;;
    forks) bash $R/forks/scripts/check_session.sh $J > $H/logs/forks-$label.log 2>&1
           note "forks | $(tail -1 $H/logs/forks-$label.log)" ;;
  esac
  note "  ($st: $(( $(date +%s) - t0 )) s, load $(cut -d' ' -f1-3 /proc/loadavg))"
done
