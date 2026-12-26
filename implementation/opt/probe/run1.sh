#!/bin/bash
# semantics.jl on the stage's build and on plain Julia: logs/semantics*.log      tools-local/onnode.sh -c 2 -m 16G -t 10:00 -- <this>
D=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound; U=/p/tmp/$USER/tw/opt; source $R/env.sh >/dev/null 2>&1; ulimit -c 0; export TMPDIR=$U/tmp JULIA_LOAD_PATH="@:@stdlib"
for b in build plain; do
  [ $b = build ] && JT=$R/wt/memr-juliab || JT=$R/julia-vanilla
  { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)"; JULIA_DEPOT_PATH=$U/depot-$b: $JT/julia --startup-file=no $D/semantics.jl; } > $D/../logs/semantics-$b.log 2>&1
done
