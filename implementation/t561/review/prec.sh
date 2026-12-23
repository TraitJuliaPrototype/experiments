#!/bin/bash
H=$(cd "$(dirname "$0")" && pwd); for t in wt/s475r-julia2 wt/t561-julia; do ( export TREE=$t; source $H/env.inc; { header; $J $H/prec.jl; } > $H/logs/prec-$ARM.log  2>&1 ); done
R=$H; while [ ! -f $R/env.sh ]; do R=$(dirname $R); done; source $R/env.sh; { echo "v1.13.2, julia-vanilla"; $R/julia-vanilla/julia --startup-file=no $H/prec.jl plain; } > $H/logs/prec-vanilla.log 2>&1
echo "== base < > stage"; diff $H/logs/prec-s475r-julia2.log $H/logs/prec-t561-julia.log; echo "== vanilla < > stage, plain"; diff <(sed 1d $H/logs/prec-vanilla.log) <(sed 1d $H/logs/prec-t561-julia.log | head -24)
