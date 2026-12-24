#!/bin/bash
# j.sh [julia arguments]: the build's julia in this stage's root and depot, in the project PROJ (default work/)
R=/p/projects/coen/julia-trait-bound; D=$R/wt/sch-depot-${SET:-main}; mkdir -p $D
export JULIA_DEPOT_PATH=$D:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/sch-tmp; cd $R/wt/sch-root
exec ${JULIA:-$R/wt/ops-julia2/julia} --startup-file=no --project=${PROJ:-work} "$@"
