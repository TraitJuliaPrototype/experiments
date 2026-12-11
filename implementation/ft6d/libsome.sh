#!/bin/bash
# FT-6d: some of the library's test files, each in a process of its own. On a compute node:
#     tools-local/onnode.sh -c 4 -- bash experiments/implementation/ft6d/libsome.sh <julia tree> <library tree> file.jl…
R=$(cd "$(dirname "$0")/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
J=$R/$1/julia; L=$R/$2; shift 2
for f in "$@"; do
  out=$(nice -n 10 $J --startup-file=no --project=$L -e "using Test; @testset \"$f\" begin include(\"$L/test/$f\") end" 2>&1); rc=$?
  [ $rc = 0 ] && echo "PASS $f" || { echo "FAIL $f (exit $rc)"; echo "$out" | tail -40; }
done
