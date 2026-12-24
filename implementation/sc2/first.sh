#!/bin/bash
# first.sh [rounds]: the first check of a program (probes/streams.jl, ways `public` and `build`), the base and the stage by turns: the
# tree, program, way, fully typed, build Base (s), the first check (s), again (s), code instances. TERMINAL=1: at a terminal
source /p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2/env.sh; head_of
for i in $(seq 0 ${1:-5}); do for p in ${P:-silent hello target}; do for w in ${W:-public build}; do for a in base stage; do
  if [ $a = base ]; then export ROOT=$R/wt/sc2-base-root DEPOT=$R/wt/sc2-base-depot; else export ROOT=$R/wt/sc2-root DEPOT=$R/wt/sc2-depot; fi
  export PROJ=$ROOT/work WORK=$ROOT/work; run="bash $S2/j.sh $S2/probes/streams.jl $p $w"
  x=$(if [ -n "$TERMINAL" ]; then script -qc "$run" /dev/null < /dev/null | tr -d '\r'; else $run 2>&1 < /dev/null; fi | grep -a "STREAMS\|ERROR"); [ $i = 0 ] || echo "$a	$x"; done; done; done; done
echo "medians of the first check"; :
