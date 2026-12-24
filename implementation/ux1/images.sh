#!/bin/bash
# writes the package images of the user's environment (SET=off|on), timed
R=/p/projects/coen/julia-trait-bound; SET=${SET:-off}; J=${JULIA:-$R/wt/ops-julia2/julia}
W=$R/wt/ux1-root/work; [ "$SET" = on ] && W=$R/wt/ux1-root/work-on
export JULIA_DEPOT_PATH=$R/wt/ux1-depot-$SET:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/ux1-tmp; mkdir -p $TMPDIR; cd $W
hostname; date -Is; time $J --startup-file=no --project=. -e 'using Pkg; Pkg.precompile(; timing=true)'
