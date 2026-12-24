#!/bin/bash
# images.sh: the package images of the stage's root
source /p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2/env.sh; cd $WORK
export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}
$J --startup-file=no --project=. -e 'using Pkg; Pkg.precompile()' 2>&1 | tail -5
