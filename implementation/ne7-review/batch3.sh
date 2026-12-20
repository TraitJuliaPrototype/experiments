#!/bin/bash
# The review of ne7, third batch: finding 356's probe in one world (p356c.jl), ne7 then ne6 (the control).
H=$(cd "$(dirname "$0")" && pwd); R=$(cd $H/../../../.. && pwd)
for lib in ne7r ne6r; do
  export LIB=$R/wt/$lib-tw DEPOT=$R/wt/$lib-depot
  source $H/common.sh
  { header; timeout 1200 nice -n 10 $J --project=$LIB $H/p356c.jl 2>&1 | filt | grep -v '^\s*$' | cut -c1-400; echo "exit ${PIPESTATUS[0]}"; } > $H/logs/p356c-$lib.log
  cat $H/logs/p356c-$lib.log
done
