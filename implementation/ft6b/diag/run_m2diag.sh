#!/bin/bash
# FT-6b's merge: n84 and n86 with their whole output, and the C-181 probe (c181_passed9.jl), on julia-next.
R=$(cd "$(dirname "$0")/../../../.." && pwd); H=$R/experiments/implementation/ft6b
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
bash $H/gate_full.sh m2 n84_package_composes.jl n86_base_declared.jl
nice -n 10 $R/julia-next/julia --startup-file=no --project=$R/TraitWorld $H/diag/c181_passed9.jl > $H/logs/c181-m2.log 2>&1
tail -40 $H/logs/c181-m2.log
