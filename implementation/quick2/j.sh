#!/bin/bash
# j.sh [julia arguments]: the stage's julia in its root and depot, in the project PROJ (default work/)
R=/p/projects/coen/julia-trait-bound; D=${DEPOT:-$R/wt/quick2-depot}; mkdir -p $D $R/wt/quick2-tmp
export JULIA_DEPOT_PATH=$D:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/quick2-tmp; cd ${AT:-$R/wt/quick-root/work}
exec ${JULIA:-$R/wt/ops-julia2/julia} --startup-file=no --project=${PROJ:-$R/wt/quick-root/work} "$@"
