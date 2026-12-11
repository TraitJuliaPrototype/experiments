#!/bin/bash
R=/p/projects/coen/julia-trait-bound; source $R/env.sh >/dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
$R/wt/ft3-julia/julia --startup-file=no --project=$R/wt/ft3-tw $R/experiments/implementation/ft6c/diag/n95dbg3.jl 2>&1 | grep -v "^\s*@ \|^\s*\[[0-9]" | head -40
