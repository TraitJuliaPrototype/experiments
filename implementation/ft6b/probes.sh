#!/bin/bash
# FT-6b: FT-6's probe programs (../ft6/prog/) as trimmed builds under --trim=safe on wt/ft3-julia, against a session
# (trimprobe.jl): logs/probe-<label>.log and logs/probe-<label>-<program>.build.log.
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/ft6b/probes.sh <label> [programs…]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
nice -n 10 "$R/${JT:-wt/ft3-julia}/julia" --startup-file=no "$H/trimprobe.jl" "$@"
