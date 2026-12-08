#!/bin/bash
# W-191: one round of the loop. The forks' images for julia-next (env_forks), then classify.sh and summary.sh.
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- experiments/implementation/e566/iterate.sh <label>
# -> logs/iter-<label>.log, logs/sites-<name>.tsv
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_NUM_PRECOMPILE_TASKS=8 JULIA_SESSION_STORE=0
L=$H/logs/iter-$1.log
{ echo "# W-191 round $1: next $(git -C $R/julia-next rev-parse --short=10 HEAD), TraitWorld $(git -C $R/TraitWorld rev-parse --short=10 HEAD), forks $(git -C $R/forks rev-parse --short=10 HEAD) $(git -C $R/forks diff --quiet || echo '+changes'); $(date -Iseconds); $(hostname)"
  t0=$(date +%s)
  "$R/julia-next/julia" --startup-file=no --project="$R/forks/env_forks" -e 'using Pkg; Pkg.precompile(; timing = false)' 2>&1 | tail -5
  echo "images: $(( $(date +%s) - t0 )) s"
  bash "$H/classify.sh"
  bash "$H/summary.sh"
} > "$L" 2>&1
cat "$L"
