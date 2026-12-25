#!/bin/bash
source "$(dirname "$0")/env.sh"; K=$R/wt/keep-exp/implementation/kept
export JULIA_LOAD_PATH=@:$R/wt/krv-work/keeps:@stdlib K PH PATCH=${PATCH:-}; jl $PH/cycles.jl "$@" 2>&1 | cut -c1-700
