#!/bin/bash
R=$(cd "$(dirname "$0")/../../../.." && pwd); H=$R/experiments/implementation/ft6b
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
timeout 2400 nice -n 10 $R/julia-next/julia --startup-file=no --project=$R/TraitWorld $H/diag/c181_pkg.jl > $H/logs/c181-pkg.log 2>&1
echo "exit $?"; tail -20 $H/logs/c181-pkg.log
