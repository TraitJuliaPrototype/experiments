#!/bin/bash
# j.sh [julia arguments]: the stage's julia in its root and depot, in the project PROJ (default work/)
source /p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2/env.sh; cd ${AT:-$WORK}
exec $J --startup-file=no --project=${PROJ:-$WORK} "$@"
