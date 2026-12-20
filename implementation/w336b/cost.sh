#!/bin/bash
# w336b (E-700): the costs, the julia trees alternating process by process. prog/dispatchcost.jl (the review's costab
# case, with `atset`: a miss of a method at a set), K rounds per shape, N first calls each, with the library and with no
# trait package (no hook: none of the stage runs); then the invalidation-heavy load (../w336/cost.sh's: TraitWorld,
# TraitCSV, TraitTables, TraitMakie from their images, with Julia's invalidation log), three runs per tree, alternating.
#     tools-local/onnode.sh -c 4 -m 24G -t 2:00:00 -- bash <this> <label> <library tree> <julia tree> ... [dispatch|load as PARTS]
# logs/cost-<label>.log (grep `dispatchcost:`, `load run`)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; LIB=$R/$2; shift 2; TREES="$@"; K=${K:-5}; N=${N:-4000}; P=$R/experiments/implementation/w156/env_demo
L=$H/logs/cost-$label.log; mkdir -p $H/logs
v() { $R/$1/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null; }
dep() { echo $R/wt/w336b-depot/cost-$(basename $1):$R/.julia-depot:; }
echo "# cost $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $(for t in $TREES; do echo -n "$t $(v $t), "; done)library ${LIB#$R/} $(git -C $LIB log -1 --format=%h); K=$K N=$N" > $L
for part in ${PARTS:-dispatch load}; do
  case $part in
    dispatch)
      for t in $TREES; do JULIA_DEPOT_PATH=$(dep $t) JULIA_PKG_OFFLINE=true nice -n 10 $R/$t/julia --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1; done
      for with in with without; do
        for shape in $([ $with = with ] && echo "atset nested nofree flat" || echo "nested flat"); do
          for k in $(seq $K); do
            for t in $TREES; do
              echo "$t: $(JULIA_DEPOT_PATH=$(dep $t) JULIA_PKG_OFFLINE=true timeout 300 nice -n 10 $R/$t/julia --startup-file=no --project=$LIB $H/prog/dispatchcost.jl $with $shape $N 2>&1 | tail -1)" >> $L
            done
          done
        done
      done ;;
    load)
      for t in $TREES; do
        echo "$t images: $(JULIA_DEPOT_PATH=$(dep $t) JULIA_PKG_OFFLINE=true timeout 3000 nice -n 10 $R/$t/julia --startup-file=no --project=$P -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie' 2>&1 | grep -ci precompil) precompiling lines" >> $L
      done
      for k in 1 2 3; do
        for t in $TREES; do
          out=$(JULIA_DEPOT_PATH=$(dep $t) JULIA_PKG_OFFLINE=true JULIA_MEMBER_CHECKS_REPORT=1 timeout 600 nice -n 10 $R/$t/julia --startup-file=no --project=$P $R/experiments/implementation/audit/load_invalidations.jl TraitWorld,TraitCSV,TraitTables,TraitMakie 5 2>&1)
          echo "$t load run $k: $(echo "$out" | grep -E '^# loaded' | head -1) | $(echo "$out" | grep -E '^# tags' | head -1) | $(echo "$out" | grep -E '^member checks:' | tail -1) | $(echo "$out" | grep -ci 'Precompiling') precompiling lines" >> $L
        done
      done ;;
  esac
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
