#!/bin/bash
# tails.sh: tails.jl on the changed Julia, plain and under the setting `all`, three processes each by turns, and once on v1.13.2.
source "$(dirname "$0")/env.sh"; JN=$R/wt/keep-julia/julia; JV=$R/julia-vanilla/julia
{ head_of
for i in 1 2 3; do
  echo "### product setting (plain code), run $i"; $JN --startup-file=no $D/tails.jl 2>&1
  echo "### setting all, run $i"; $JN --startup-file=no --compile-by-facts=all $D/tails.jl 2>&1
done
echo "### setting all, this script's own functions owner-only"; TAILS_SEAL=1 $JN --startup-file=no --compile-by-facts=all $D/tails.jl 2>&1
echo "### setting all, profiles"; TAILS_PROFILE=1 $JN --startup-file=no --compile-by-facts=all $D/tails.jl 2>&1 | sed -n '/### profile/,$p' | cut -c1-230 | tail -n 90
echo "### v1.13.2"; $JV --startup-file=no $D/tails.jl 2>&1; cat /proc/loadavg; } > $D/logs/tails.log
tail -5 $D/logs/tails.log
