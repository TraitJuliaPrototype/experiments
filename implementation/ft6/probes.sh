#!/bin/bash
# FT-6's probes on a compute node (trimprobe.jl): the programs of prog/ as trimmed builds, against a session.
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/ft6/probes.sh <label> [programs…]
# DRIVER=<juliac-buildscript.jl> builds with another driver (the tree's head before FT-6: wt/ft3-scratch/ft6-head-trimming).
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
nice -n 10 "$R/wt/ft3-julia/julia" --startup-file=no "$H/trimprobe.jl" "$@"
