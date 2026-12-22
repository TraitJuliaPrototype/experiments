#!/bin/bash
# Question 3 (E-739): tools-local/onnode.sh -c 4 -t 30:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/q3.sh <label>
source "$(dirname "$0")/common.sh"
{ header; for a in control top local base end two; do echo "=== $a"; $J --project=$LIB $H/q3.jl $a; done
  LIB=$R/wt/ne6-tw; header; echo "=== two, the engine before ne7"; $J --project=$LIB $H/q3.jl two; } 2>&1 | filt > $H/logs/q3-$1.log
