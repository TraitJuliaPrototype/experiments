#!/bin/bash
# FT-5's controls and runs on a compute node (README.md): controls.sh <what> <tag>
#   gate <name>  one gate on wt/ft1-julia with the library at wt/ft1-tw: logs/<name>-<tag>.log
#   quick     n93, n94, n95 and FT-4's n83, n84, n85
#   gates     every gate in force and the stage gates, LIB=wt/ft1-tw, on wt/ft1-julia
#   libtests  the library's test files, each in a process of its own
#   x8        X-8: a package's precompile with the second net and without it (x8.jl)
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
ulimit -c 0     # no core dumps in the workspace
export JULIA_DEPOT_PATH=$R/wt/ft5-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
J=$R/wt/ft1-julia/julia
what=$1; tag=$2
mkdir -p "$H/logs"
one() {
  t0=$(date +%s)
  nice -n 10 $J --startup-file=no --project=$R/wt/ft1-tw "$R/experiments/implementation/gates/$1.jl" > "$H/logs/$1-$tag.log" 2>&1
  echo "$1 exit $? ($(( $(date +%s) - t0 )) s)"
}
case $what in
  gate) one $3 ;;
  quick) for g in n93_added_behaviour_checked n94_ambiguity_loaded_together n95_second_net_membership n83_package_check n84_package_composes n85_check_leaves_nothing; do
           [ -f "$R/experiments/implementation/gates/$g.jl" ] && one $g; done ;;
  gates) LIB=wt/ft1-tw bash "$R/experiments/implementation/gates/run_all.sh" wt/ft1-julia > "$H/logs/gates-$tag.log" 2>&1; echo "gates exit $?" ;;
  libtests) bash "$R/experiments/implementation/ft1/libtests_each.sh" wt/ft1-julia wt/ft1-tw > "$H/logs/libtests-each-$tag.log" 2>&1; echo "libtests done" ;;
  x8)
    for l in ${4:-tables:TraitTables:TableCore odecore:ODECore:ODECore}; do
      IFS=: read lab pkg mod <<< "$l"
      nice -n 10 $J --startup-file=no --project="$R/experiments/implementation/ft4/env-$lab" "$H/x8.jl" "$pkg" "$mod" "$lab-$tag" > "$H/logs/x8-$lab-$tag.log" 2>&1
      echo "x8 $lab exit $?"
    done ;;
esac
