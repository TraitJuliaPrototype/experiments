#!/bin/bash
# run.sh <probe.jl> [arguments]: one probe, by ARM=stage|base
source "$(dirname "$0")/env.sh"; head_of; f=$1; shift; jl $PH/$f "$@"
