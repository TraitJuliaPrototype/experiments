#!/bin/bash
# w336 (E-689): what the fix costs plain code beside the library. (1) prog/dispatchcost.jl, both shapes, with the library
# and with no trait package, three runs each in fresh processes; (2) an invalidation-heavy load: TraitWorld, TraitCSV,
# TraitTables and TraitMakie (../w156/env_demo) from their images, with Julia's invalidation log on
# (../audit/load_invalidations.jl) and the member checks' counts, three runs (../w316-review/inval.sh's load). The images
# are written first into the stage's depot by the julia under test; a run that precompiles is marked.
#     tools-local/onnode.sh -c 4 -m 24G -t 1:30:00 -- bash <this> <label> <julia tree> <library tree> [dispatch|load ...]
# logs/cost-<label>.log (grep `dispatchcost:`, `load run`)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia; P=$R/experiments/implementation/w156/env_demo
export JULIA_DEPOT_PATH=$R/wt/w336-depot/cost-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/cost-$label.log
echo "# cost $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" >> $L
for part in ${@:-dispatch load}; do
  case $part in
    dispatch)
      nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
      for k in 1 2 3; do
        for shape in flat nested; do
          timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/dispatchcost.jl with $shape 1000 >> $L 2>&1
          timeout 300 nice -n 10 $J --startup-file=no $H/prog/dispatchcost.jl without $shape 1000 >> $L 2>&1
        done
      done ;;
    load)
      echo "images: $(timeout 3000 nice -n 10 $J --startup-file=no --project=$P -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie' 2>&1 | grep -ci precompil) precompiling lines" >> $L
      for k in 1 2 3; do
        out=$(JULIA_MEMBER_CHECKS_REPORT=1 timeout 600 nice -n 10 $J --startup-file=no --project=$P $R/experiments/implementation/audit/load_invalidations.jl TraitWorld,TraitCSV,TraitTables,TraitMakie 5 2>&1)
        echo "load run $k: $(echo "$out" | grep -E '^# loaded' | head -1) | $(echo "$out" | grep -E '^# tags' | head -1) | $(echo "$out" | grep -E '^member checks:' | tail -1) | $(echo "$out" | grep -ci 'Precompiling') precompiling lines" >> $L
      done ;;
  esac
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
