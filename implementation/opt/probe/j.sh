#!/bin/bash
# Julia on this stage's trees     tools-local/onnode.sh -c 4 -m 24G -t 30:00 -- <this> [args]      (P=<project>)
source "$(dirname "$0")/common.sh"; J="$JT/julia --startup-file=no --project=${P:-$ROOT/work}"; cd ${CD:-$ROOT}; $J "$@"
