#!/bin/bash
# The ports' trait layers loaded without a check, the engine's setting on (with it off `stats` does not load without `@warn_not_fully_typed`).
export SETTING=on; source "$(dirname "$0")/common.sh"; cd $AH
{ header; for r in 1 2 3; do for p in containers toml stats; do for a in none check; do $J --project=$LIB cost-load.jl $a $p 2>&1 | grep -A4 '^LOAD\|rror' | cut -c1-600; done; done; done; } > logs/cost2-$1.log 2>&1
