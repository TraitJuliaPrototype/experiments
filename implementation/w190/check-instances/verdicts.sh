#!/bin/bash
# E-559 (a) on the three ports (a compute node): tools-local/onnode.sh -c 4 -t 00:40:00 -- bash <this file>
R=/p/projects/coen/julia-trait-bound; cd $R; source env.sh > /dev/null 2>&1
H=$R/experiments/implementation/w190/check-instances; L=$H/logs; mkdir -p $L
J="$R/julia-next/julia --startup-file=no -t 1"
hdr() { echo "# E-559 (a) $(date -Is) | julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) | $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)"; }
{ hdr; $J --project=$R/experiments/implementation/w159/envs/H/demo $H/verdicts.jl TraitTables TraitCSV 2>&1 | grep -v "^┌\|^│\|^└"; } > $L/verdicts-tables.log
{ hdr; $J --project=$R/TraitMakie $H/verdicts.jl TraitMakie 2>&1 | grep -v "^┌\|^│\|^└"; } > $L/verdicts-makie.log
{ hdr; $J --project=$R/TraitDifferentialEquations $H/verdicts.jl TraitDifferentialEquations 2>&1 | grep -v "^┌\|^│\|^└"; } > $L/verdicts-ode.log
tail -n 3 $L/verdicts-*.log
{ hdr; cd $R/forks && $J --project=$R/forks/env_forks $H/verdicts.jl CSV DataFrames Tables 2>&1 | grep -v "^┌\|^│\|^└"; cd $R; } > $L/verdicts-forks.log
tail -n 3 $L/verdicts-forks.log
