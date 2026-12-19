#!/bin/bash
# f294 after its review: the review's probes on a julia tree (JT, default wt/f294-julia), with a depot of its own:
# p1 (`probe-p1.jl`, the review's p1 with the predicate's new arguments), p2, p3 (TraitReport's report program), p5,
# from `../f294-review/`. Logs: logs/<probe>-<label>.log.
#     DEPOT=wt/f294-depot tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this> <label> [p1 p2 p3 p5]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; shift
JT=${JT:-wt/f294-julia}; J=$R/$JT/julia; V=$H/../f294-review
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/f294-depot}:$R/wt/f294-review-depot:$R/.julia-depot:
for p in ${@:-p1 p2 p3 p5}; do
  L=$H/logs/$p-$label.log
  echo "# $p $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
  case $p in
    p1) nice -n 10 $J -t1 --startup-file=no $H/probe-p1.jl >> $L 2>&1 ;;
    p2) nice -n 10 $J -t1 --startup-file=no --project=$R/TraitWorld $V/p2.jl >> $L 2>&1 ;;
    p3) VERIFY=0 nice -n 10 $J -t1 --startup-file=no --project=$V/env-demo $V/p3.jl $R/experiments/implementation/w135/apps/report.jl >> $L 2>&1 ;;
    p5) nice -n 10 $J -t1 --startup-file=no $V/p5.jl >> $L 2>&1 ;;
  esac
  echo "exit $?" >> $L
  echo "$p: $(tail -1 $L)"
done
