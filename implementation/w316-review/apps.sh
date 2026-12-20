#!/bin/bash
# w316-review (E-682): which members the demonstrators' programs note and check in a session, on one julia tree
# (JULIA_MEMBER_CHECKS_REPORT=2: each member noted with no answer, then the checks' counts at exit). Where `next` and the
# fix note the same members, the box's note adds no check to that program, and a difference of its trimmed binary comes
# from the rest of the change. Run after sizes.sh (its depot's images).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this> <label> <julia tree> [app ...]
# Logs: logs/apps-<label>.log, logs/apps-<label>-<app>.trace.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; J=$T/julia; shift 2; P=$R/experiments/implementation/w156/env_demo
export JULIA_DEPOT_PATH=$R/wt/w316r-depot/sizes-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/apps-$label.log
echo "# apps $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null)" >> $L
D=$(mktemp -d -p $R/wt/w316r-depot)
awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
CSV=$R/experiments/interfaces/App/data/sample.csv
for app in ${@:-table report plot ode}; do
  case $app in table) a="$D/t.csv" ;; report) a="$CSV $D/s.png" ;; plot) a="$D/s.png" ;; *) a= ;; esac
  (cd $D && JULIA_MEMBER_CHECKS_REPORT=2 timeout 900 nice -n 10 $J -t 1 --startup-file=no --project=$P -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $R/experiments/implementation/w135/apps/$app.jl $a > $H/logs/apps-$label-$app.trace 2>&1)
  echo "$app: exit $?; member note lines $(grep -c '^member note:' $H/logs/apps-$label-$app.trace); naming Dynamic $(grep '^member note:' $H/logs/apps-$label-$app.trace | grep -c 'Dynamic'); $(grep '^member checks:' $H/logs/apps-$label-$app.trace | tail -1)" >> $L
done
rm -rf $D
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
