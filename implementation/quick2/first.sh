#!/bin/bash
# first.sh: first.jl three times cold, three times warm
R=/p/projects/coen/julia-trait-bound; H=$R/wt/quick-exp/implementation/quick2; mkdir -p $R/wt/quick2-tmp/f; hostname; date -Is; cat /proc/loadavg
for i in 1 2 3; do for a in cold warm; do echo "--- $a"; $H/j.sh $H/first.jl $R/wt/quick2-tmp/f $a 2>&1 | grep " ms, of"; done; done
