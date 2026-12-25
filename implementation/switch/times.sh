#!/bin/bash
# condition 6, by turns, this stage against the base: a session's first check with the engine off (TableCore, ODECore: load322.jl), and the
# precompilation of the ports with the engine on, one package after another in a depot that holds the library alone. logs/times-<label>.log
#     tools-local/onnode.sh -c 4 -m 30G -t 2:00:00 -- bash <this> <label> [turns]
H0=$(cd "$(dirname "$0")" && pwd); o=$H0/logs/times-$1.log; n=${2:-5}; P="TraitTables TraitCSV TraitMakie TraitDifferentialEquations"
arm() { export STAGE=$1 ENGINE=$2 DSET=times; source $H0/common.sh; D=${JULIA_DEPOT_PATH%%:*}; }
{ for s in base switch; do for e in off on; do ( arm $s $e; header; $J --project=$WORK -e 'using TraitTables, TraitDifferentialEquations' 2>&1 | tail -1 ); done; done
  for i in $(seq $n); do for s in base switch; do
    ( arm $s off; for m in "TraitTables TableCore" "TraitDifferentialEquations ODECore"; do echo -n "turn $i $s "; $J --project=$WORK $H0/load322.jl $m 2>&1 | grep "^first check"; done )
    ( arm $s on; for p in $P; do rm -rf $D/compiled/v*/$p; done
      for p in $P; do t0=$(date +%s%N); $J --project=$WORK -e "Base.compilecache(Base.identify_package(\"$p\"), devnull, devnull)" > /dev/null 2>&1; rc=$?; echo "turn $i $s precompile $p $(( ($(date +%s%N) - t0) / 1000000 )) ms (exit $rc)"; done )
  done; done; echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } > $o 2>&1
python3 - $o <<'P'
import re, sys, statistics as S
d = {}
for l in open(sys.argv[1]):
    if m := re.match(r"turn \d+ (\w+) first check of (\w+) \(\w+\): ([\d.]+) s", l): d.setdefault("first check, engine off, " + m[2], {}).setdefault(m[1], []).append(float(m[3]))
    if m := re.match(r"turn \d+ (\w+) precompile (\w+) (\d+) ms", l): d.setdefault("precompile, engine on, " + m[2], {}).setdefault(m[1], []).append(int(m[3]) / 1000)
tot = {}
for k, v in d.items():
    b, s = S.median(v["base"]), S.median(v["switch"]); print(f"{k:55} base {b:7.2f} s  switch {s:7.2f} s  {100 * (s / b - 1):+.1f} %   {v}")
    if k.startswith("pre"):
        for a in v: tot[a] = [x + y for x, y in zip(tot.get(a, [0] * len(v[a])), v[a])]
b, s = S.median(tot["base"]), S.median(tot["switch"]); print(f"{'precompile, engine on, the four':55} base {b:7.2f} s  switch {s:7.2f} s  {100 * (s / b - 1):+.1f} %")
P
