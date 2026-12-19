#!/bin/bash
# m305 review (E-629): NetworkDynamics' subset (ndport/scripts/r3_nd_tests.jl, env ../w194/env-nd; two known failures,
# diffusion_test and inhomogeneous_test) on the fix, as ../m305/suites.sh's `nd` runs it, with the member checks'
# report; the review's own depot first (wt/m305-review-depot/nd), the stage's suites depot read after it.
#     tools-local/onnode.sh -c 16 -m 64G -t 1:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true JULIA_MEMBER_CHECKS_REPORT=1 JULIA_NUM_PRECOMPILE_TASKS=12
T=wt/m305-julia; J=$R/$T/julia; D=$R/wt/m305-review-depot/nd; mkdir -p $D
S=$H/logs/nd-fix.log
echo "# nd fix $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T (built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null)) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) ndport $(git -C $R/ndport log -1 --format=%h)" > $S
t0=$(date +%s)
JULIA_DEPOT_PATH=$D:$R/wt/m305-depot-suites:$R/.julia-depot: nice -n 10 $J --startup-file=no --threads=2 --project=$R/experiments/implementation/w194/env-nd $R/ndport/scripts/r3_nd_tests.jl > $H/logs/nd-fix.out 2>&1
rc=$?
echo "nd | exit $rc | $(grep -E '^Test Summary|Pass|Fail|Error' $H/logs/nd-fix.out | tr '\n' ' ' | cut -c1-600)" >> $S
echo "  (nd: $(( $(date +%s) - t0 )) s, load $(cut -d' ' -f1-3 /proc/loadavg)) $(bash $H/../m305/counts.sh $H/logs/nd-fix.out)" >> $S
cat $S
