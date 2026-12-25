#!/bin/bash
# The entries' verdicts of the path's modules (path.jl).   [ARM=base] tools-local/onnode.sh -c 4 -m 30G -t 40:00 -- bash wt/ode-exp/implementation/ode/path.sh <label> [module…]
source "$(dirname "$0")/common.sh"; l=$1; shift; o=$AH/logs/path-$l.log
{ header; for p in TraitTables TraitCSV TraitMakie; do echo "$p $(git -C $ROOT/$p rev-parse --short HEAD)"; done; $J --project=$WORK $AH/path.jl "$@" 2>&1; echo "exit $?"; } > $o; grep "^MODULE\|^ERROR\|^exit" $o
