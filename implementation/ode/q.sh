#!/bin/bash
S=/p/projects/coen/julia-trait-bound/wt/ode-tmp/srv-$1; n=q$(date +%s%N); cp $2 $S/$n.tmp; mv $S/$n.tmp $S/$n.jl; for i in $(seq 1 ${T:-1100}); do [ -f $S/$n.out ] && break; sleep 0.5; done; cat $S/$n.out
