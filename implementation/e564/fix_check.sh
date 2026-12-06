#!/bin/bash
# E-564 (b): after the fix of the load path (TraitWorld, _first_op_key!): the images written again, the trace and the
# timed import, the library's suite
cd /p/projects/coen/julia-trait-bound
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
L=experiments/implementation/e564/logs
(cd forks && ../julia-next/julia --startup-file=no --project=env_forks -e 'using CSV, DataFrames' > /dev/null 2>&1)   # the images, written again
TAG=-fix experiments/implementation/e564/trace_load.sh
TAG=-fix experiments/implementation/e564/load_profile.sh | grep -A3 "whole import"
julia-next/julia --startup-file=no --project=TraitWorld TraitWorld/test/runtests.jl > $L/lib-fix.log 2>&1; echo "TW $?" | tee -a $L/lib-fix.log
grep -E "Test Summary|Fail|Error" $L/lib-fix.log | head -5
