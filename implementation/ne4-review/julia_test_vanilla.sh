#!/bin/bash
# The control of julia_test.sh: the same test file (julia ne4-review) run by plain Julia v1.13.2 (julia-vanilla, read
# only), where conditional_change takes no interpreter: the new tests must fail there (the hook is never called).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/julia_test_vanilla.sh <label>
source "$(dirname "$0")/common.sh"
label=$1
export JULIA_LOAD_PATH="@stdlib"
JV="$R/julia-vanilla/julia --startup-file=no"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia-vanilla $(git -C $R/julia-vanilla rev-parse --short HEAD)"
  echo "julia tree: $(git -C $R/wt/ne4r-julia rev-parse --short HEAD) $(git -C $R/wt/ne4r-julia log -1 --format=%s)"
  cd $R/wt/ne4r-julia/Compiler/test
  timeout 1500 nice -n 10 $JV -e 'Base.eval(Main, :(__custom_compiler_active = true)); using Test; @testset "AbstractInterpreter" begin include("AbstractInterpreter.jl") end' 2>&1 | grep -v "^   \[\|^Stacktrace\|^  \[" | head -80
  echo "exit $?"; } 2>&1 | tee $H/logs/julia-test-vanilla-$label.log
