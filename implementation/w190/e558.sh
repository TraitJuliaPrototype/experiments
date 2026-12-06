#!/bin/bash
# E-558: strict mode's cost at TraitTables with TraitCSV's load (GT-2), as E-516's row: w145/loads/load.jl, one thread,
# a warm-up and 3 runs without strict mode, then with it. Run on a compute node:
#     tools-local/onnode.sh -c 4 -t 00:40:00 -- bash experiments/implementation/w190/e558.sh
R=$(cd "$(dirname "$0")/../../.." && pwd)
ENV=$R/experiments/implementation/w159/envs/H/demo
export JULIA_DEPOT_PATH=$R/.julia-depot/agent-depots/e558:$R/.julia-depot:
J="$R/julia-next/julia --startup-file=no --history-file=no -t 1 --project=$ENV"
LOG=$R/experiments/implementation/w190/logs/e558${E558_TAG:+-$E558_TAG}.log; mkdir -p "$(dirname "$LOG")"
echo "# E-558 | julia $($R/julia-next/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') | TraitWorld $(git -C $R/TraitWorld rev-parse --short HEAD)$([ -z "$(git -C $R/TraitWorld status --porcelain --untracked-files=no)" ] || echo '*') | $(hostname) | load $(cut -d' ' -f1-3 /proc/loadavg)" > "$LOG"
$J -e 'using TraitTables, TraitCSV' > /dev/null 2>&1          # precompile
for mode in plain strict; do
  for r in 0 1 2 3; do
    if [ $mode = strict ]; then out=$(JULIA_TW_STRICT=1 $J $R/experiments/implementation/w145/loads/load.jl walk TraitTables TraitCSV 2>&1 | grep '^LOAD')
    else out=$($J $R/experiments/implementation/w145/loads/load.jl walk TraitTables TraitCSV 2>&1 | grep '^LOAD'); fi
    [ $r = 0 ] || echo "$mode run $r | load $(cut -d' ' -f1-3 /proc/loadavg) | $out" >> "$LOG"
  done
done
cat "$LOG"
