#!/bin/bash
# x3_detail.sh <app>: x3_detail.jl in gate n74's environment with the library tree LIB (default wt/ft1-tw), Julia JT (default wt/ft1-julia)
R=$(cd "$(dirname "$0")/../../.." && pwd); U=$R/experiments/implementation
env=$(mktemp -d -p "$R/experiments/implementation/ft1"); trap 'rm -rf "$env"' EXIT
python3 $U/w159/mkenv.py $U/w134/env_demo $env $R/TraitWorld=$R/${LIB:-wt/ft1-tw}
VERIFY=0 TABLE_PLAIN=0 REPORT_PLAIN=0 ODE_PLAIN=0 $R/${JT:-wt/ft1-julia}/julia --startup-file=no --project=$env $U/ft1/x3_detail.jl "$1"
