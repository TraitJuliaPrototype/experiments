#!/bin/bash
# A program on an arm: A=<arm> bash probe.sh <file.jl> [julia flags]
source "$(dirname "$0")/common.sh"; f=$1; shift; header; exec $J "$@" --project=$LIB $f
