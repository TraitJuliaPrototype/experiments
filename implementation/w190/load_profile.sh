#!/bin/bash
# GT-2: load_profile.jl in K fresh processes each, strict mode off and on (a compute node; the E-558 environment).
#     tools-local/onnode.sh -c 4 -t 00:30:00 -- bash experiments/implementation/w190/load_profile.sh <label> [K=5]
R=$(cd "$(dirname "$0")/../../.." && pwd); label=$1; K=${2:-5}
ENV=$R/experiments/implementation/w159/envs/H/demo
export JULIA_DEPOT_PATH=$R/.julia-depot/agent-depots/e558:$R/.julia-depot:
J="$R/julia-next/julia --startup-file=no --history-file=no -t 1 --project=$ENV"
D=$R/experiments/implementation/w190/logs/profile-$label; mkdir -p $D
$J -e 'using TraitTables, TraitCSV' > /dev/null 2>&1
for k in $(seq 1 $K); do
  $J $R/experiments/implementation/w190/load_profile.jl $D/off-$k > /dev/null 2>&1
  JULIA_TW_STRICT=1 $J $R/experiments/implementation/w190/load_profile.jl $D/on-$k > /dev/null 2>&1
done
python3 - "$D" "$K" <<'PY'
import sys, re, collections
d, K = sys.argv[1], int(sys.argv[2])
for mode in ("off", "on"):
    tot = collections.Counter(); n = 0; walls = []
    for k in range(1, K + 1):
        sec = None
        for line in open(f"{d}/{mode}-{k}.summary"):
            if line.startswith("load_profile"):
                walls.append(float(re.search(r"wall ([\d.]+)", line).group(1))); n += int(re.search(r"samples (\d+)", line).group(1))
            elif line.startswith("## by the outermost"): sec = "o"
            elif line.startswith("##"): sec = None
            elif sec == "o" and line.strip():
                c, name = line.split(None, 1); tot[name.strip()] += int(c)
    print(f"{mode}: walls {sorted(walls)} ms; samples {n}")
    for name, c in tot.most_common(15): print(f"   {c/K:8.1f}  {name}")
PY
