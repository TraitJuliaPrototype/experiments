#!/bin/bash
# FT-3's control: E-566's program csvdf as a trimmed build on the FT-3 trees (wt/ft3-julia, the forks with the FT-3
# library: env_forks here), in a depot of its own; the verifier's errors in the log's summary line (0 expected).
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft3/csvdf.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); IMPL=$R/experiments/implementation
source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1
NAME=ft3-$1-csvdf JULIA_TREE=wt/ft3-julia TW=wt/ft3-tw DEPOT=$R/wt/ft3-depot LOGDIR=$H/logs OUTDIR=$R/wt/ft3-scratch \
  PKGS="CSV DataFrames" bash "$IMPL/w166/build_c.sh" ../../e566/prog/csvdf "$H/env_forks" > "$H/logs/ft3-$1-csvdf.stdout" 2>&1
python3 "$IMPL/w135/summarize.py" "$H/logs/w166c-ft3-$1-csvdf.build.log" | head -1
ls -la "$R/wt/ft3-scratch/w166c-ft3-$1-csvdf" 2>/dev/null
