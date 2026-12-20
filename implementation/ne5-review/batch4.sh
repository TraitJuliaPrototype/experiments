#!/bin/bash
# The review's fourth batch (julia ne3): R1D; the predicate's control on R1D and R7C (R7C is another class).
H=$(cd "$(dirname "$0")" && pwd)
bash $H/rows.sh r4 r1d
RUNNER=$H/ctl_holds.jl bash $H/rows.sh ctlholds-r2 r1d r7c
