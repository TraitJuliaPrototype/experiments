#!/bin/bash
# all of them, two jobs of 32 cores each side by side: tests/run.sh   (on the login node; it starts the jobs)
H=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound; cd $R; N="tools-local/onnode.sh -c 32 -m 150G -t 3:00:00 --"
$N bash -c "for s in sweep relate callside oldrand fuzz-keep; do bash $H/\$s.sh; done; source $H/common.sh; cd $H; { header; \$J failed.jl; } > logs/failed-\$A.log 2>&1; tail -n 1 logs/failed-\$A.log" > wt/price-tmp/tests1.out 2>&1 &
$N bash -c "export DEPOT=$R/wt/price-depot/tests-img; bash $H/images.sh; bash $H/rand.sh; bash $H/randimg.sh" > wt/price-tmp/tests2.out 2>&1 &
wait
