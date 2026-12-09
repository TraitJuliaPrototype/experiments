#!/bin/bash
# W-191: one program's trimmed build on the forks (julia-next, or the tree JULIA_TREE names; env_forks), the verifier's errors and the build's
# report of its sets.  build1.sh <program> <label>  -> logs/build/w166c-w191-<label>-<program>.build.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); IMPL=$R/experiments/implementation
source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1
p=$1; label=$2
NAME=w191-$label-$p JULIA_TREE=${JULIA_TREE:-julia-next} LOGDIR=$H/logs/build OUTDIR=$H/out PKGS="CSV DataFrames" \
  bash "$IMPL/w166/build_c.sh" ../../e566/prog/$p "$R/forks/env_forks" > "$H/logs/build/w191-$label-$p.stdout" 2>&1
f=$H/logs/build/w166c-w191-$label-$p.build.log
python3 "$IMPL/w135/summarize.py" "$f" | head -1 | sed 's|.*/||'
ls -la "$H/out/w166c-w191-$label-$p" 2>/dev/null
