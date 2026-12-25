#!/bin/bash
# b.sh [julia arguments]: the base: Julia `next` (308e704cce) and the merged library and ports, in a root and a depot of their own
R=/p/projects/coen/julia-trait-bound
export JULIA=$R/wt/decl-julia/julia WORK=$R/wt/keep-base/work DEPOT=$R/wt/keep-depot-base:$R/.julia-depot
exec bash "$(dirname "$0")/j.sh" "$@"
