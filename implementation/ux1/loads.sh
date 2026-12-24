#!/bin/bash
# loads.sh: a process that only loads the session's packages, off and on by turns, ten times each (s, wall)
R=/p/projects/coen/julia-trait-bound; export JULIA_PKG_OFFLINE=true; hostname; cat /proc/loadavg
for i in $(seq 0 10); do for s in off on; do W=$R/wt/ux1-root/work; [ $s = on ] && W=$R/wt/ux1-root/work-on; cd $W; export JULIA_DEPOT_PATH=$R/wt/ux1-depot-$s:$R/.julia-depot
a=$(date +%s.%N); $R/wt/ops-julia2/julia --startup-file=no --project=. -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics'; b=$(date +%s.%N); echo "$i $s $(echo "$b - $a" | bc)"; done; done
