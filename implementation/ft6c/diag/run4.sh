#!/bin/bash
R=/p/projects/coen/julia-trait-bound; source $R/env.sh >/dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
J=$R/wt/ft3-julia/julia; D=$R/experiments/implementation/ft6c/diag
echo "== n92dbg4"; $J --startup-file=no --project=$R/experiments/implementation $D/n92dbg4.jl 2>&1 | tail -8
