#!/bin/bash
# loads.sh [n]: base and stage by turns, n times (default 2): the precompilation of the library, then of each package over it, one worker, in an empty depot (the
# packages of others come from the workspace's); then the loads, five new processes each, by turns; the sizes of the images
source "$(dirname "$0")/env.sh"; head_of; N=${1:-2}; P="TraitCSV TraitTables TraitMakie TraitDifferentialEquations"
export JULIA_SESSION_STORE=0 JULIA_NUM_PRECOMPILE_TASKS=1
side() { [ $1 = b ] && { J=$R/wt/ends-julia/julia W=$R/wt/keep-base/work; } || { J=$R/wt/keep-julia/julia W=$R/wt/keep-root/work; }; DP=$R/wt/keep-tmp/loads-$1; export JULIA_DEPOT_PATH=$DP:$R/.julia-depot:; }
pre() { local t=$(date +%s%N); $J --startup-file=no --project=$W -e "using $1" > /dev/null 2>&1 || echo "FAILED $1"; echo -n " $1 $(( ($(date +%s%N) - t) / 1000000 ))"; }
# (what others' packages need of this julia's is compiled first and kept: a round before the first)
for i in $(seq 0 $N); do for a in b j; do side $a; mkdir -p $DP
  for p in TraitWorld $P; do rm -rf $DP/compiled/v1.13/$p; done
  [ $i = 0 ] && echo -n "(warming) "; echo -n "precompiled, $a, ms:"; for p in TraitWorld $P; do pre $p; done; echo
done; done
for i in 1 2 3 4 5; do for a in b j; do side $a; $J --startup-file=no --project=$W -e "
  t0 = time_ns(); using TraitWorld; t1 = time_ns(); using ${P// /, }; t2 = time_ns()
  println(\"loaded, $a, ms: TraitWorld \", (t1 - t0) ÷ 10^5 / 10, \", the packages \", (t2 - t1) ÷ 10^5 / 10)"; done; done
for a in b j; do side $a; echo -n "images, $a, MB:"; for p in TraitWorld $P; do echo -n " $p $(cat $DP/compiled/v1.13/$p/*.so | wc -c | awk '{printf "%.1f", $1/1e6}')"; done; echo; done; cat /proc/loadavg
