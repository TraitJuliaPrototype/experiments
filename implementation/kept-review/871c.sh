#!/bin/bash
source "$(dirname "$0")/env.sh"; head_of; K=$PH/../kept
export JULIA_LOAD_PATH=@:$KRV-work/keeps:@stdlib K PH PATCH=${PATCH:-}; jl $PH/871c.jl 2>&1 | cut -c1-700
