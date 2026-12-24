#!/bin/bash
# streams.sh [rounds]: probes/streams.jl by turns: program, way, fully typed, build Base (s), the first check (s), the check again (s), code instances. TERMINAL=1: at a terminal
source /p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2/env.sh; export ROOT; head_of
for i in $(seq 0 ${1:-3}); do for p in ${P:-silent hello target}; do for w in ${W:-plain start types}; do
  run="bash $S2/j.sh $S2/probes/streams.jl $p $w"; export PROJ=$WORK
  x=$(if [ -n "$TERMINAL" ]; then script -qc "$run" /dev/null < /dev/null | tr -d '\r'; else $run 2>&1 < /dev/null; fi | grep -a "STREAMS\|ERROR"); [ $i = 0 ] || echo "$x"; done; done; done
