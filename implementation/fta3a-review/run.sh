#!/bin/bash
# The Opus review of FT-A3 (e), (a): every probe, logs in logs/<probe>-<label>.log. On a compute node:
#     tools-local/onnode.sh -c 4 -m 32G -t 0:45:00 -- bash <this> <label> [probes threads image tablecore n75]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; shift
JA=$R/wt/fta3a-julia/julia; JN=$R/julia-next/julia
DA=$R/wt/fta3a-review-depot; DN=$R/wt/fta3a-review-depot-next; mkdir -p $DA $DN
hdr() { echo "# $1 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | fta3a $(git -C $R/wt/fta3a-julia log -1 --format=%h) next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/wt/fta3a-tw log -1 --format=%h)"; }
for p in ${@:-probes threads image tablecore n75 nest}; do
  L=$H/logs/$p-$label.log; hdr $p > $L
  case $p in
    imgcount) JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 300 $JA -t1 --startup-file=no --project=$R/wt/fta3a-review-exp/implementation/fta3a/env $H/imgcount.jl >> $L 2>&1 ;;
    nest) JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 300 $JA -t1 --startup-file=no $H/nest.jl >> $L 2>&1 ;;
    probes) JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 900 $JA -t1 --startup-file=no $H/probes.jl >> $L 2>&1 ;;
    threads)
      echo "## fta3a" >> $L; JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 300 $JA -t2 --startup-file=no $H/threads.jl >> $L 2>&1
      echo "## next" >> $L; JULIA_DEPOT_PATH=$DN:$R/.julia-depot: nice -n 10 timeout 300 $JN -t2 --startup-file=no $H/threads.jl >> $L 2>&1 ;;
    image)
      rm -rf $DA/compiled/v1.13/RecPkg
      echo "## writes the image" >> $L; JULIA_LOAD_PATH="@:@stdlib:$H" JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 600 $JA --startup-file=no $H/image.jl >> $L 2>&1
      echo "## loads the image" >> $L; JULIA_LOAD_PATH="@:@stdlib:$H" JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 600 $JA --startup-file=no $H/image.jl >> $L 2>&1 ;;
    tablecore)
      P=$R/wt/fta3a-review-exp/implementation/fta3a/env
      for k in 0 1 2; do
        JULIA_DEPOT_PATH=$DN:$R/.julia-depot: nice -n 10 timeout 900 $JN -t1 --startup-file=no --project=$P $H/tablecore.jl next-$k >> $L 2>&1
        JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 900 $JA -t1 --startup-file=no --project=$P $H/tablecore.jl fta3a-$k >> $L 2>&1
      done ;;
    odecore)
      P=$R/wt/fta3a-review-exp/implementation/fta3a/env-odecore
      for k in 0 1; do
        JULIA_DEPOT_PATH=$DN:$R/.julia-depot: nice -n 10 timeout 1200 $JN -t1 --startup-file=no --project=$P $H/odecore.jl next-$k >> $L 2>&1
        JULIA_DEPOT_PATH=$DA:$R/.julia-depot: nice -n 10 timeout 1200 $JA -t1 --startup-file=no --project=$P $H/odecore.jl fta3a-$k >> $L 2>&1
      done ;;
    n75)
      # the gate on the head, with this review's depot in front of the stage's (whose forks' images it reads, never writes)
      JULIA_DEPOT_PATH=$DA:$R/wt/fta3a-depot:$R/.julia-depot: nice -n 10 timeout 900 $JA --startup-file=no --project=$R/wt/fta3a-tw $R/experiments/implementation/gates/n75_load_compiles.jl >> $L 2>&1; echo "exit $?" >> $L ;;
  esac
  echo "$p: done ($(grep -c . $L) lines)"
done
