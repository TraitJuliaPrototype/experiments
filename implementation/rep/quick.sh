#!/bin/bash
# rep: comp's first result, once with its reports timed, and what is compiled in it.   tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash <this> <label>
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; arm typed; O=$LOGS/$1
{ header; $J --project=$PROJ -e 'using TraitWorld' 2>&1; $J --project=$PROJ -e 'using Lab' > /dev/null 2>&1; ls -s --block-size=1K $DB/$TAG/compiled/v1.13/TraitWorld/*.so
  for i in 1 2 3; do $J --project=$PROJ $RH/../comp/ttfx.jl 2>/dev/null; done; $J --project=$PROJ $RH/reports.jl $O
  $J --project=$PROJ --trace-compile=$O.trace --trace-compile-timing $RH/../comp/ttfx.jl 2>/dev/null
} 2>&1 | tee $O.log
awk '/precompile/{t=$0; sub(/^#= */,"",t); print t}' $O.trace | sort -rn | cut -c1-230 | head -${N:-50}; awk '{for(i=1;i<=NF;i++) if($i=="ms"){s+=$(i-1); n++; break}} END{print s " ms compiled,", n, "methods"}' $O.trace
