#!/bin/bash
# runsteps.sh <probe> <limit seconds> <step ...>: the probe once per step, each in its own process under the limit
H=$(cd "$(dirname "$0")" && pwd); cd "$H/probes"; p=$1; lim=$2; shift 2
for s in "$@"; do
  echo "== step $s"; timeout "$lim" bash "$H/run.sh" "$p.jl" "$s" 2>&1 | grep -v '^\[ Info\|^WARNING' | cut -c1-400; echo "   rc=${PIPESTATUS[0]}"
done
