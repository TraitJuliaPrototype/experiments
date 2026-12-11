#!/bin/bash
# FT-6d (W-192; the decisions on the review of FT-6c's choices, 2026-12-11): a round of checks. On a compute node:
#     tools-local/onnode.sh -c 32 -t 6:00:00 -- bash experiments/implementation/ft6d/round.sh <label> [steps…]
# JT=<julia tree> (default julia-next), LIB=<library tree> (default TraitWorld). Steps, in the order given (default:
# build n70 gates libeach tde forks mbuilds): build (tools-local/build.sh JT); n70 (gate n70 8 times, its closures case
# 8 times); gates (every gate in force and every stage gate); sel (GATES='<pattern> …': those gates); libeach (the
# library's test files, each in a process of its own); tde (the ODE port's suite); forks (forks/scripts/check_session.sh);
# mbuilds (the four demonstrators' programs trimmed, ../w158/m-builds.sh: julia-next and TraitWorld only).
# Restartable: name the steps left. Logs: logs/<step>-<label>.log, the summary logs/round-<label>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; shift
STEPS=${@:-build n70 gates libeach tde forks mbuilds}
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
JT=${JT:-julia-next}; LIB=${LIB:-TraitWorld}; J=$R/$JT/julia
rev() { git -C "$R/$1" log -1 --format=%h; }
S=$H/logs/round-$label.log
note() { echo "$*" | tee -a "$S"; }
note "# round $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $JT $(rev $JT) $LIB $(rev $LIB) TDE $(rev TraitDifferentialEquations) forks $(rev forks)"
for st in $STEPS; do
  t0=$(date +%s)
  case $st in
    build) (cd "$R" && tools-local/build.sh $JT > /dev/null 2>&1); note "build | $(tail -1 $R/$JT/tw-build.log)"
           grep -q "BUILD EXIT 0" $R/$JT/tw-build.log || exit 1 ;;
    n70) # (a label of its own: n70repeat.sh appends to ../ft6b/logs/n70-<label>.log)
         JT=$JT bash $R/experiments/implementation/ft6b/n70repeat.sh ft6d-$label gate 8 > /dev/null
         JT=$JT bash $R/experiments/implementation/ft6b/n70repeat.sh ft6d-$label closures 8 > /dev/null
         mv $R/experiments/implementation/ft6b/logs/n70-ft6d-$label.log $H/logs/n70-$label.log
         note "n70 | $(grep -E '^gate|^case|pass' $H/logs/n70-$label.log | tail -4 | tr '\n' ' ')" ;;
    gates) LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $JT > $H/logs/gates-$label.log 2>&1
           note "gates | $(grep -E '^gates:|^stage gates:' $H/logs/gates-$label.log | tr '\n' ' ') | $(grep '^FAIL' $H/logs/gates-$label.log | tr '\n' ' ')" ;;
    sel) : > $H/logs/sel-$label.log
         for p in ${GATES:-'n*'}; do LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $JT "$p" >> $H/logs/sel-$label.log 2>&1; done
         note "sel | $(grep -c '^PASS' $H/logs/sel-$label.log) passed | $(grep '^FAIL' $H/logs/sel-$label.log | tr '\n' ' ')" ;;
    libeach) echo "# libeach $label $JT $(rev $JT) $LIB $(rev $LIB)" > $H/logs/libeach-$label.log
             nice -n 10 $J --startup-file=no --project=$R/$LIB $R/experiments/implementation/ft3/libtests.jl $R/$LIB >> $H/logs/libeach-$label.log 2>&1
             note "libeach | $(grep '^files:' $H/logs/libeach-$label.log) | $(grep '^FAIL' $H/logs/libeach-$label.log | tr '\n' ' ')" ;;
    tde) (cd $R/TraitDifferentialEquations && nice -n 10 $J --startup-file=no --project=. -e 'using Pkg; Pkg.test()') > $H/logs/tde-$label.log 2>&1
         note "tde | exit $? | $(grep -E 'tests passed|Some tests did not pass|Testing .* tests passed' $H/logs/tde-$label.log | tail -1)" ;;
    forks) bash $R/forks/scripts/check_session.sh $J > $H/logs/forks-$label.log 2>&1
           note "forks | $(tail -1 $H/logs/forks-$label.log)" ;;
    mbuilds) bash $R/experiments/implementation/w158/m-builds.sh ft6d-$label > /dev/null 2>&1
             note "mbuilds | $(tail -4 $R/experiments/implementation/w158/logs/m-builds-ft6d-$label.log | tr '\n' ' ')" ;;
  esac
  note "  ($st: $(( $(date +%s) - t0 )) s, load $(cut -d' ' -f1-3 /proc/loadavg))"
done
