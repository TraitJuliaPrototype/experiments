#!/bin/bash
# time.sh: five loads of the library and the four ports, as the dossier's §4.5, with the validation of deep code done and skipped, N rounds by turns:
# instructions and CPU seconds of the process (user), wall ms of the `using`.   tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/time.log; export JULIA_NUM_THREADS=1; N=${N:-5}
U="using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations"; E="t = time_ns(); $U; println(round((time_ns() - t) / 1e6; digits = 1))"
{ header; for a in off on; do ( A=$a; source $H/common.sh; for i in 1 2; do $J --project=$WORK -e "$E"; done > /dev/null 2>&1 ); done
for i in $(seq $N); do for a in off on; do ( A=$a; source $H/common.sh; for k in 1 2 3 4 5; do perf stat -x, -e instructions:u,user_time -o $TMPDIR/ps $J --project=$WORK -e "$E" > $TMPDIR/wall 2>/dev/null
  echo "RUN $a $(awk -F, '/instructions/ {i = $1} /user_time/ {u = $1} END {print i / 1e9, u / 1e9}' $TMPDIR/ps) $(cat $TMPDIR/wall)"; done ); done; done
cat /proc/loadavg; } > $L 2>&1
python3 - $L >> $L <<'P'
import sys, statistics as st
v = {"off": [], "on": []}
for l in open(sys.argv[1]):
    if l.startswith("RUN"): _, a, i, u, w = l.split(); v[a].append((float(i), float(u), float(w)))
for k, n in enumerate(("instructions, G", "CPU, s", "wall of `using`, ms")):
    a, b = [st.median(x[k] for x in v[z]) for z in ("off", "on")]
    print(f"SUM {n}: median of {len(v['off'])} loads: validated {a:.3f}, skipped {b:.3f}, saved {a - b:.3f} ({100 * (1 - b / a):.1f} %)" + (f"; five loads: {5 * (a - b):.2f} of {5 * a:.2f} s" if k == 1 else ""))
P
grep SUM $L
