#!/bin/bash
# b.sh [julia arguments]: the base's julia (the tree stage prt was built on) and library, in its root, with a depot of this stage in front
R=/p/projects/coen/julia-trait-bound
export JULIA=$R/wt/chk4-julia/julia WORK=$R/wt/prt-root/work DEPOT=$R/wt/keep-depot-base:$R/wt/prt-depot:$R/.julia-depot
mkdir -p $R/wt/keep-depot-base; AT=${AT:-$R/wt/keep-root/work} exec bash "$(dirname "$0")/j.sh" "$@"
