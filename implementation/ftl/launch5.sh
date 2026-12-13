#!/bin/bash
# after b5: the probes and the tool, statediff, the loads (E-589), the full run on wt/ftl-load-julia
W=/p/projects/coen/julia-trait-bound; H=$W/wt/ftl-root/experiments/implementation/ftl; cd $W
until grep -q "BUILD" $H/logs/b5.srun 2>/dev/null; do sleep 20; done
grep -q "BUILD OK" $H/logs/b5.srun || exit 1
tools-local/onnode.sh -c 4 -t 1:30:00 -- bash $H/job5a.sh > $H/logs/job5a.srun 2>&1 &
tools-local/onnode.sh -c 4 -t 1:00:00 -- bash $W/wt/ftl-root/experiments/implementation/ftl-load-review/statediff/run.sh b5 wt/ftl-load-julia "0 5 15" > $H/logs/statediff-b5.srun 2>&1 &
CUTS="15 0" tools-local/onnode.sh -c 4 -t 2:00:00 -- bash $H/cmp.sh b5 > $H/logs/cmp-b5.srun 2>&1 &
JT=wt/ftl-load-julia tools-local/onnode.sh -c 16 -t 5:00:00 -- bash $H/fullrun.sh r2 > $H/logs/fullrun-r2.srun 2>&1 &
wait
