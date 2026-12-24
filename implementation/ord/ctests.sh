#!/bin/bash
# Julia's own tests of inference, effects and the inliner on a tree.   tools-local/onnode.sh -c 5 -m 40G -t 1:00:00 -- bash <this> <tree>
source "$(dirname "$0")/common.sh"; export JULIA_DEPOT_PATH=$R/wt/ord-depot/ctests-$(basename $1):; unset JULIA_LOAD_PATH; cd $1/test; ulimit -c 0
JULIA_CPU_THREADS=5 $1/julia --startup-file=no --check-bounds=yes runtests.jl Compiler/inference Compiler/effects Compiler/inline Compiler/irpasses Compiler/AbstractInterpreter Compiler/invalidation worlds 2>&1 | tail -60 > $LOGS/ctests-$(basename $1).log
