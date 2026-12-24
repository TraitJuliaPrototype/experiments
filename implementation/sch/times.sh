#!/bin/bash
# times.sh [session=target]: three timed sessions and one traced, side by side, each on a node of its own and in a project of its own
# (the session writes files), into logs/<session>-{1,2,3,trace}.*; run images.sh first
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch; s=${1:-target}
for k in 1 2 3 trace; do W=$R/wt/sch-root/work-$k; rm -rf $W; mkdir -p $W; cp $R/wt/sch-root/work/{Project,Manifest}.toml $H/../ux1/data/*.csv $W/
  T=; [ $k = trace ] && T=1
  WORK=$W TRACE=$T $R/tools-local/onnode.sh -c 4 -- $H/run.sh $s-$k sessions/$s.jl > $R/wt/sch-tmp/times-$s-$k.out 2>&1 & done; wait; tail -n 3 $R/wt/sch-tmp/times-$s-*.out
