#!/bin/bash
# The review of ne7, second batch: rows W1 (rewritten: the declared function's own check passes, with a residual) and W4
# on ne7 and the present check; the probe of finding 356 again, with the worlds each check took (ne7, then ne6).
H=$(cd "$(dirname "$0")" && pwd); R=$(cd $H/../../../.. && pwd)
bash $H/rows.sh r2 w1 w4
SETTING=off bash $H/rows.sh present-r2 w1 w4
for lib in ne7r ne6r; do
  export LIB=$R/wt/$lib-tw DEPOT=$R/wt/$lib-depot
  source $H/common.sh
  { header; timeout 1200 nice -n 10 $J --project=$LIB $H/p356.jl afterQ 2>&1 | filt | grep -v '^\s*$' | cut -c1-300; echo "exit ${PIPESTATUS[0]}"; } > $H/logs/p356-$lib-worlds.log
  tail -4 $H/logs/p356-$lib-worlds.log
done
