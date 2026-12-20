#!/bin/bash
# w336 and w336b merged (the member hook at composite positions, the cache invariant): julia-next built at the merged head (4d0484c6b0), then the full
# oracle matrix on it (tools/oracles/oracles.sh: corpus, gates, lib, suites, mbuilds, base, scan, record, sagc).
#     tools-local/onnode.sh -c 32 -t 3:00:00 -m 96G -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
cd "$R"; source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
L=$H/logs/merge-smoke-$label.log
echo "# merge-smoke $label $(date -Is) $(hostname) | julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) experiments $(git -C $R/experiments log -1 --format=%h)" > $L
if ! grep -q "BUILD EXIT 0" "$R/julia-next/tw-build.log" 2>/dev/null || [ "$(git -C $R/julia-next log -1 --format=%H)" != "$(cat $H/logs/merge-built-head 2>/dev/null)" ]; then
  echo "## build" >> $L
  bash "$R/tools-local/build.sh" julia-next >> $L 2>&1
  tail -1 "$R/julia-next/tw-build.log" >> $L
  grep -q "BUILD EXIT 0" "$R/julia-next/tw-build.log" || { echo "BUILD FAILED" >> $L; exit 1; }
  git -C $R/julia-next log -1 --format=%H > $H/logs/merge-built-head
fi
echo "## oracles" >> $L
bash "$R/experiments/tools/oracles/oracles.sh" "$R/julia-next" "merge-w336-$label" >> $L 2>&1
cat "$R/experiments/implementation/oracle-runs/merge-w336-$label/summary.md" >> $L 2>/dev/null
