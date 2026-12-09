#!/bin/bash
# Item 4 of X-1: each package's own tests under coverage (cov.sh). On a compute node, from the workspace root:
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft-audit/run_cov.sh [labels…]
# DataFrames' suite (about 17 minutes of tests on the build, forks/logs) is not run: not minutes.
H=$(cd "$(dirname "$0")" && pwd)
C=$H/cov.sh
for l in ${@:-tables csv plotcore odecore columncore forkcsv}; do
    case $l in
        tables)     $C tables TraitTables TraitTables/src TraitTables/test/runtests.jl ;;
        csv)        $C csv TraitCSV TraitCSV/src pkg: ;;
        plotcore)   $C plotcore experiments/implementation/w134/env_demo TraitMakie/src TraitMakie/test/runtests.jl ;;
        odecore)    $C odecore TraitDifferentialEquations TraitDifferentialEquations/lib/ODECore/src TraitDifferentialEquations/test/runtests.jl ;;
        columncore) $C columncore forks/env_forks forks/Tables/src pkg:Tables ;;
        forkcsv)    $C forkcsv forks/env_forks forks/CSV/src pkg:CSV 1800 ;;
    esac
done
