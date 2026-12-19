#!/bin/bash
# C-192 (E-615): the phi scan (scan/run_scan.jl) on a julia tree (JT, default wt/c192-julia; the base: JT=julia-next)
# over the targets: corpus (the must-refuse corpus, TraitWorld), table report plot ode (the demonstrators' programs in
# the demo environment w156/env_demo: the session and the build's check of main), lib (the library's test files).
# Depot: DEPOT (default wt/c192-depot-scan) in front of the workspace's. Logs: logs/scan-<target>-<label>.log.
#     tools-local/onnode.sh -c 4 -m 48G -t 2:00:00 -- bash <this> <label> [corpus table report plot ode lib]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; shift
JT=${JT:-wt/c192-julia}; J=$R/$JT/julia
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/c192-depot-scan}:$R/.julia-depot:
mkdir -p $R/${DEPOT:-wt/c192-depot-scan}
S=$H/scan/run_scan.jl; P=$R/experiments/implementation/w156/env_demo; A=$R/experiments/implementation/w135/apps
D=$(mktemp -d); awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
CSV=$R/experiments/interfaces/App/data/sample.csv
for t in ${@:-corpus table report plot ode lib}; do
  L=$H/logs/scan-$t-$label.log
  echo "# scan $t $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) TDE $(git -C $R/TraitDifferentialEquations log -1 --format=%h)" > $L
  t0=$(date +%s)
  case $t in
    corpus) nice -n 10 $J -t1 --startup-file=no --project=$R/TraitWorld $S $label corpus >> $L 2>&1 ;;
    table)  (cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/table.jl $D/t.csv) >> $L 2>&1 ;;
    report) (cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/report.jl $CSV $D/s.png) >> $L 2>&1 ;;
    plot)   (cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/plot.jl $D/s.png) >> $L 2>&1 ;;
    ode)    (cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/ode.jl) >> $L 2>&1 ;;
    lib)    nice -n 10 $J -t1 --startup-file=no --project=$R/TraitWorld $S $label script $R/experiments/implementation/ft3/libtests.jl $R/TraitWorld >> $L 2>&1 ;;
  esac
  echo "exit $? ($(( $(date +%s) - t0 )) s)" >> $L
  echo "$t: $(grep -E '^phiscan:' $L | tail -1) [$(tail -1 $L)]"
done
rm -rf "$D"
