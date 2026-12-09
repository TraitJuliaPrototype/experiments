#!/bin/bash
# E-568: one program's trimmed build on julia-next.  build.sh <program> <label> -> logs/build/w166c-e568-<label>-<program>.build.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); IMPL=$R/experiments/implementation
source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1
p=$1; label=$2
NAME=e568-$label-$p JULIA_TREE=julia-next LOGDIR=$H/logs/build OUTDIR=$H/out PKGS="TraitWorld" \
  bash "$IMPL/w166/build_c.sh" ../../e568/prog/$p "$R/forks/env_forks" > "$H/logs/build/e568-$label-$p.stdout" 2>&1
f=$H/logs/build/w166c-e568-$label-$p.build.log
python3 "$IMPL/w135/summarize.py" "$f" | head -1 | sed 's|.*/||'
