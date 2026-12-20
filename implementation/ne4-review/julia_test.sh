#!/bin/bash
# The test the Julia change needs (julia ne4-review, off ne3 f5889f50ce): Compiler/test/AbstractInterpreter.jl of the
# review's julia tree, run by the build of ne3 (wt/ne3-julia, read only; the branch changes no source), against the
# built compiler (Base.Compiler), as the file runs in Julia's test suite without a Compiler package.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/julia_test.sh <label>
source "$(dirname "$0")/common.sh"
label=$1
export JULIA_LOAD_PATH="@stdlib"
{ header; echo "julia tree: $(git -C $R/wt/ne4r-julia rev-parse --short HEAD) $(git -C $R/wt/ne4r-julia log -1 --format=%s)"
  cd $R/wt/ne4r-julia/Compiler/test
  timeout 1500 nice -n 10 $J -e 'Base.eval(Main, :(__custom_compiler_active = true)); using Test; @testset "AbstractInterpreter" begin include("AbstractInterpreter.jl") end'
  echo "exit $?"; } 2>&1 | tee $H/logs/julia-test-$label.log
