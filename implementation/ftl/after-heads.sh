#!/bin/bash
# wait for the heads' build, then the heads' job
H=/p/projects/coen/julia-trait-bound/wt/ftl-root/experiments/implementation/ftl
until grep -q "BUILD" $H/logs/heads.srun 2>/dev/null; do sleep 20; done
grep -q "BUILD OK" $H/logs/heads.srun && /p/projects/coen/julia-trait-bound/tools-local/onnode.sh -c 8 -t 2:30:00 -- bash $H/heads.sh > $H/logs/heads-job.srun 2>&1
