#!/bin/bash
# FT-6's control: E-566's program csvdf as a trimmed build on the FT-6b trees (wt/ft3-julia; the forks with the FT-6
# library: ../ft3/env_forks), in the depot wt/ft3-depot; the verifier's errors in the log's summary line (0 expected).
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft6b/csvdf.sh <label> [program]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); IMPL=$R/experiments/implementation
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1
p=${2:-csvdf}
NAME=ft6b-$1-$p JULIA_TREE=wt/ft3-julia TW=wt/ft3-tw DEPOT=$R/wt/ft3-depot LOGDIR=$H/logs OUTDIR=$R/wt/ft3-scratch \
  PKGS="CSV DataFrames" bash "$IMPL/w166/build_c.sh" ../../e566/prog/$p "$IMPL/ft3/env_forks" > "$H/logs/ft6b-$1-$p.stdout" 2>&1
python3 "$IMPL/w135/summarize.py" "$H/logs/w166c-ft6b-$1-$p.build.log" | head -1
ls -la "$R/wt/ft3-scratch/w166c-ft6b-$1-$p" 2>/dev/null
