#!/bin/bash
# W-195a: the enriched record oracle on p1b and p6b (next), and the typename debug probe
R=/p/projects/coen/julia-trait-bound; H=$R/wt/w195a-exp/tools/oracles; O=$R/wt/w195a-exp/implementation/w195a/runs
source $R/env.sh > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true TW_ROOT=$R
export JULIA_DEPOT_PATH=$R/wt/w195a-depot-next:$R/.julia-depot:
bash $H/record.sh julia-next $O/try2-next f294-p1b f294-p6b
cd $O && JULIA_RECORD_SESSION=1 $R/julia-next/julia -t1 --startup-file=no $R/wt/w195a-exp/implementation/w195a/debug/typename.jl $R/wt/w195a-exp/implementation/f294-review/p1b.jl 2>&1 | grep -E "^(==|  )" | grep -vE "^  (S|C)[0-9]" > $O/try2-next/typename.log
