#!/bin/bash
# X-1: the audit of each package (README.md). On a compute node, from the workspace root:
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft-audit/run_audits.sh <tag> [labels…]
# Each audit reads logs/cov-<label>.info where cov.sh wrote it (run_cov.sh).
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
export JULIA_DEPOT_PATH=$R/wt/ftaudit-depot:$R/.julia-depot JULIA_PKG_OFFLINE=true
J=${JULIA:-$R/wt/ft3-julia/julia}
tag=$1; shift
declare -A ENV MOD
ENV[tables]=TraitTables;                        MOD[tables]=TraitTables
ENV[csv]=TraitCSV;                              MOD[csv]=TraitCSV
ENV[plotcore]=TraitMakie;                       MOD[plotcore]=TraitMakie.PlotCore
ENV[odecore]=TraitDifferentialEquations/lib/ODECore; MOD[odecore]=ODECore
ENV[columncore]=forks/env_forks;                MOD[columncore]=Tables.ColumnCore
ENV[forkcsv]=forks/env_forks;                   MOD[forkcsv]=CSV
ENV[dataframes]=forks/env_forks;                MOD[dataframes]=DataFrames
labels=${@:-tables csv plotcore odecore columncore forkcsv dataframes}
for l in $labels; do
    s=$(date +%s)
    nice -n 10 $J --startup-file=no --project="$R/${ENV[$l]}" "$H/audit.jl" "$l-$tag" "${MOD[$l]}" > "$H/logs/audit-$l-$tag.log" 2>&1
    echo "$l exit $? $(( $(date +%s) - s )) s"
    # item 4, where the package's tests ran under coverage (run_cov.sh)
    [ -f "$H/logs/cov-$l.info" ] && $J --startup-file=no "$H/covapply.jl" "$H/logs/audit-$l-$tag.tsv" "$H/logs/cov-$l.info"
done
