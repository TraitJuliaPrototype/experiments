#!/bin/bash
E=/p/projects/coen/julia-trait-bound/wt/ftl-root/experiments
bash $E/implementation/ftl-load-review/run_all.sh b4 wt/ftl-load-julia
bash $E/tools/cachecheck/run.sh b4 wt/ftl-load-julia
bash $E/tools/cachecheck/run.sh heads2 julia-next
