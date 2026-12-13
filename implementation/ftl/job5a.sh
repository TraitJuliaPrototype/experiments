#!/bin/bash
E=/p/projects/coen/julia-trait-bound/wt/ftl-root/experiments
bash $E/implementation/ftl-load-review/run_all.sh b5 wt/ftl-load-julia
bash $E/tools/cachecheck/run.sh b5 wt/ftl-load-julia
