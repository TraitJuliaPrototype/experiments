#!/bin/bash
# FT-A3 step (c)'s preconditions (fc1), E-604, E-605: the reports (fta3b's reports.jl, E-601's ten programs and four verify_main's) and
# fully typed mode's faults per code instance (faults.jl), on a julia tree (JT; default wt/fc1-julia; the base:
# JT=julia-next) with the workspace's TraitWorld (unified 929d206), one thread. Logs: logs/reports-<label>.log,
# logs/faults-<label>.tsv; with VERIFY=<keys.tsv>, logs/verify-<label>.txt.
#     DEPOT=wt/fc1-depot JT=wt/fc1-julia tools-local/onnode.sh -c 4 -m 32G -t 1:00:00 -- bash <this> <label> [reports] [faults]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; shift
JT=${JT:-wt/fc1-julia}; J=$R/$JT/julia; LIB=$R/${LIB:-TraitWorld}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fc1-depot}:$R/.julia-depot:
echo "# probes $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo +dirty)"
for w in ${@:-reports faults}; do
  t0=$(date +%s)
  case $w in
    reports) nice -n 10 $J -t1 --startup-file=no --project=$LIB $H/../fta3b/reports.jl > $H/logs/reports-$label.log 2>&1 ;;
    faults) nice -n 10 $J -t1 --startup-file=no --project=$LIB $H/faults.jl $H/logs/faults-$label.tsv > $H/logs/faults-$label.err 2>&1 ;;
    verify) nice -n 10 $J -t1 --startup-file=no --project=$LIB $H/faults.jl $H/logs/verify-$label.txt verify $VERIFY > $H/logs/verify-$label.err 2>&1 ;;
  esac
  echo "$w: exit $? ($(( $(date +%s) - t0 )) s)"
done
