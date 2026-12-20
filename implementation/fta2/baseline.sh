#!/bin/bash
# E-645's control: the present check (the corpus runner, rule 10 at the module's end and the program's check included) on
# the sampled rows: the corpus's ten and this probe's two.
set -u
R=$(cd "$(dirname "$0")/../../../.." && pwd)
D=$(cd "$(dirname "$0")" && pwd)
export JULIA_DEPOT_PATH=$R/wt/fta2-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
ulimit -c 0; ulimit -v 16000000
J="$R/wt/w197-julia/julia --startup-file=no --project=$R/wt/fta2-tw"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg)"
  CORPUS_DIR=$R/wt/fta2-exp/implementation/must-refuse/rows timeout 900 nice -n 10 $J "$D/corpus_run.jl" -v A1 A3 A5 X6 E R1 R2 X9 D1 B2 P1 P2 N1
  CORPUS_DIR=$D/rows timeout 600 nice -n 10 $J "$D/corpus_run.jl" -v H1 G1; } 2>&1 | tee "$D/logs/baseline-present.log"
