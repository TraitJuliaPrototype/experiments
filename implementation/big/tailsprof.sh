#!/bin/bash
# tailsprof.sh: where the worst tails of tails.jl spend their time under the setting `all`, and in plain code
source "$(dirname "$0")/env.sh"; JN=$R/wt/keep-julia/julia
{ head_of
echo "### setting all, profiles"; TAILS_PROFILE=1 $JN --startup-file=no --compile-by-facts=all $D/tails.jl 2>&1 | sed -n '/### profile/,$p' | cut -c1-200
echo "### product setting, profiles"; TAILS_PROFILE=1 $JN --startup-file=no $D/tails.jl 2>&1 | sed -n '/### profile/,$p' | cut -c1-200
} > $D/logs/tailsprof.log
