#!/bin/bash
# w316-review (E-682): an invalidation-heavy load against `next`: the demonstrators' packages loaded from their images
# (TraitWorld, TraitCSV, TraitTables, TraitMakie in ../w156/env_demo) with Julia's invalidation log on
# (../audit/load_invalidations.jl), and the member checks' counts at exit (JULIA_MEMBER_CHECKS_REPORT=1), then the same
# load with one call of each program's main in the session (the member checks only). Three runs each.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this> <label> <julia tree>     (after sizes.sh: its depot's images)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; J=$T/julia; P=$R/experiments/implementation/w156/env_demo
export JULIA_DEPOT_PATH=$R/wt/w316r-depot/sizes-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/inval-$label.log
echo "# inval $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null)" >> $L
for k in 1 2 3; do
  out=$(JULIA_MEMBER_CHECKS_REPORT=1 timeout 600 nice -n 10 $J --startup-file=no --project=$P $R/experiments/implementation/audit/load_invalidations.jl TraitWorld,TraitCSV,TraitTables,TraitMakie 5 2>&1)
  echo "run $k: $(echo "$out" | grep -E '^# loaded' | head -1) | $(echo "$out" | grep -E '^# tags' | head -1) | $(echo "$out" | grep -E '^member checks:' | tail -1) | $(echo "$out" | grep -ci 'Precompiling') precompiling lines" >> $L
done
for app in table ode; do
  D=$(mktemp -d -p $R/wt/w316r-depot); awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
  a=; [ $app = table ] && a=$D/t.csv
  out=$(cd $D && JULIA_MEMBER_CHECKS_REPORT=1 timeout 600 nice -n 10 $J -t 1 --startup-file=no --project=$P -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $R/experiments/implementation/w135/apps/$app.jl $a 2>&1)
  echo "app $app: $(echo "$out" | grep -E '^member checks:' | tail -1) | exit-lines $(echo "$out" | wc -l)" >> $L
  rm -rf $D
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
