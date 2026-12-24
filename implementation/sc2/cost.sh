#!/bin/bash
# cost.sh : what a warning of @warn_not_fully_typed costs, the base and the stage by turns: rep's small.jl and comp's ttfx.jl.   tools-local/onnode.sh -c 2 -m 20G -t 1:00:00 -- bash <this>
R=/p/projects/coen/julia-trait-bound; EH=$R/wt/sc2-exp/implementation/sc2; C=$EH/../comp
one() { ( [ $1 = base ] && export JT=$R/wt/chk4-julia LIB=$R/wt/sc2-base-root/TraitWorld || export JT=$R/wt/chk4-julia LIB=$R/wt/sc2-tw
  export WORK=$R/wt/sc2-tmp/comp-cost-$1 DB=$R/wt/sc2-depot-cost-$1 LOGS=$EH/logs TMPDIR=$R/wt/sc2-tmp; source $C/common.sh; mkdir -p $WORK; [ -d $WORK/env-typed-$LN ] || python3 $H/setup.py $WORK $LIB; arm typed; shift; "$@" ); }
small() { $J --project=$LIB $EH/../rep/small.jl 2>/dev/null | grep -a SMALL; }
ttfx() { $J --project=$PROJ $C/ttfx.jl 2>/dev/null | grep -a TTFX; }
warm() { header; $J --project=$PROJ -e 'using Lab' > /dev/null 2>&1; }
{ for a in base stage; do one $a warm; done
  for i in 0 1 2 3 4 5; do for a in base stage; do x=$(one $a small); y=$(one $a ttfx); [ $i = 0 ] || echo "$a	$x	$y"; done; done; } | tee $EH/logs/cost.log
