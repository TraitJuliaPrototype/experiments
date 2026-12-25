#!/bin/bash
source "$(dirname "$0")/env.sh"; head_of; K=$R/wt/keep-exp/implementation/kept
export JULIA_LOAD_PATH=@:$R/wt/krv-work/keeps:@stdlib K PH PATCH=${PATCH:-}; jl $PH/871c.jl 2>&1 | cut -c1-700
