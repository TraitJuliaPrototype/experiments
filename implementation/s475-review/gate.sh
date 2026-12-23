#!/bin/bash
# some gates on some builds: gate.sh "<gate>..." <build>...    Log: logs/gate-<gate>-<build>.log
source "$(dirname "$0")/env.sh"; G=$1; shift
for b in "$@"; do for g in $G; do (use $b; unset JULIA_LOAD_PATH; f=$(ls $H/../gates/$g*.jl 2>/dev/null | head -1); f=${f:-$(ls $R/wt/m510r-exp/implementation/gates/$g*.jl | head -1)}   # this branch's copy first
  { echo "# $(basename $f) | $(head_ $b)"; timeout 900 $J --startup-file=no --project=$(grep -q '^# project: TraitWorld' $f && echo $LIB || echo $R/experiments/implementation) $f 2>&1; echo "# exit $?"; } | cut -c1-400 > $H/logs/gate-$g-$b.log
  echo "$b $g: $(tail -2 $H/logs/gate-$g-$b.log | tr '\n' ' ')$(grep -c '^FAIL' $H/logs/gate-$g-$b.log) rows fail") & done; done; wait
