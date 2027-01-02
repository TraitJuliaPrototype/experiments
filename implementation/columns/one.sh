#!/bin/bash
# one script on the build.   tools-local/onnode.sh -c 4 -- bash one.sh <script.jl> [args]      PLAINRUN=1: on plain v1.13.2
source "$(dirname "$0")/common.sh"; f=$1; shift; header
if [ -n "$PLAINRUN" ]; then $PLAIN $H/$f "$@"; else $J --project=$LIB $H/$f "$@"; fi
