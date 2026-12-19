#!/bin/bash
# open issue 294 (f294): the ODE port's suite (Pkg.test) on a julia tree (JT, default wt/f294-julia) in wt/f294-tde, a
# worktree of TraitDifferentialEquations 21797a5 whose Project.toml names the workspace's TraitWorld (../../TraitWorld,
# unified 929d206; not committed), with a depot of its own (wt/f294-depot-suites).
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
label=$1; shift
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
T=${JT:-wt/f294-julia}; J=$R/$T/julia; DEP=$R/wt/f294-depot-suites; mkdir -p $DEP
S=$H/logs/suites-$label.log
rev() { git -C "$R/$1" log -1 --format=%h; }
echo "# suites $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(rev $T) TraitWorld $(rev TraitWorld) TDE $(rev wt/f294-tde)" | tee -a "$S"
t0=$(date +%s)
(cd $R/wt/f294-tde && JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=. -e 'using Pkg; Pkg.test()') > $H/logs/tde-$label.log 2>&1
echo "tde | exit $? | $(grep -E 'tests passed|Some tests did not pass|Testing .* tests passed' $H/logs/tde-$label.log | tail -1) | $(( $(date +%s) - t0 )) s" | tee -a "$S"
