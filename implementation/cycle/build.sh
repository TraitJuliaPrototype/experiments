#!/bin/bash
# build the stage's julia.   bash <this>   (from the login node; the log is wt/cycle-julia/tw-build.log)
R=/p/projects/coen/julia-trait-bound; exec $R/tools-local/onnode.sh -c 32 -m 100G -t 1:30:00 -- $R/tools-local/build.sh $R/wt/cycle-julia
