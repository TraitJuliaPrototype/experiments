#!/bin/bash
R=/p/projects/coen/julia-trait-bound; source $R/env.sh >/dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
J=$R/wt/ft3-julia/julia; D=$R/experiments/implementation/ft6c/diag
echo "== n92dbg3"; $J --startup-file=no --project=$R/experiments/implementation $D/n92dbg3.jl 2>&1 | tail -4
echo "== n92dbg3 vanilla-next"; $R/julia-next/julia --startup-file=no --project=$R/experiments/implementation $D/n92dbg3.jl 2>&1 | tail -4
echo "== mymapdbg2"; $J --startup-file=no --project=$R/wt/ft3-tw $D/mymapdbg2.jl 2>&1 | grep -v "^\s*@ \|^\s*\[[0-9]" | tail -30
echo "== n95"; $J --startup-file=no --project=$R/wt/ft3-tw $R/experiments/implementation/gates/n95_abstract_residual.jl 2>&1 | grep -v "^\s*@ \|^\s*\[[0-9]" | head -70
