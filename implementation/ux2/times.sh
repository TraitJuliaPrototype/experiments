#!/bin/bash
# the session (../sch/sessions/target.jl), plain Julia's and Python's (../ux1/sessions), by turns: one round that is not counted, then N; then ours and plain traced.
#   tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- <this>
source "$(dirname "$0")/common.sh"; N=${N:-5}; X=$U/times; rm -rf $X; mkdir -p $X
plain() { local w=$X/plain-$1; rm -rf $w; mkdir -p $w; cp $R/wt/ux1-root/work-plain/{Project,Manifest}.toml $I/ux1/data/*.csv $w/
  ( cd $w; export JULIA_DEPOT_PATH=$R/wt/ux1-depot-plain:$R/.julia-depot; unset JULIA_LOAD_PATH
    python3 $I/sch/prompt.py --log s.log --tsv s.tsv ${TRACE:+--trace s.trace} $I/ux1/sessions/plain.jl -- $R/julia-vanilla/julia --startup-file=no --banner=no --history-file=no --project=. ${TRACE:+--trace-compile=s.trace --trace-compile-timing} > s.out 2> s.err ); }
py() { local w=$X/python-$1; rm -rf $w; mkdir -p $w; cp $I/ux1/data/*.csv $w/
  ( cd $w; MPLCONFIGDIR=$U/mpl PYTHON_BASIC_REPL=1 python3 $I/sch/prompt.py --typed --prompt '>>> ' --log s.log --tsv s.tsv $I/ux1/sessions/python.py -- $R/wt/ux1-pyenv/bin/python -q > s.out 2> s.err ); }
ours() { workdir $X/ours-$1; session $X/ours-$1 $I/sch/sessions/target.jl s; }
{ header
for i in $(seq 0 $N); do ours $i; plain $i; py $i; echo "round $i done, load $(cut -d' ' -f1-3 /proc/loadavg)"; done
TRACE=1 ours trace; TRACE=1 plain trace
header
python3 -I - $X $N <<'P'
import sys, statistics as st
X, N = sys.argv[1], int(sys.argv[2])
for a in ("ours", "plain", "python"):
    runs = [[l.split("\t") for l in open(f"{X}/{a}-{i}/s.tsv").read().splitlines()[1:]] for i in range(1, N + 1)]
    tr = [l.split("\t") for l in open(f"{X}/{a}-trace/s.tsv").read().splitlines()[1:]] if a != "python" else None
    print(f"\n== {a}\ninput\tmedian s\tmin\tmax\tcompiled\tstatus")
    for k, row in enumerate(runs[0]):
        t = [float(r[k][1]) for r in runs]
        print(f"{row[0]}\t{st.median(t):.3f}\t{min(t):.3f}\t{max(t):.3f}\t{tr[k][2] if tr else '-'}\t{' '.join(sorted(set(r[k][3] for r in runs)))}")
    first = [sum(float(x[1]) for x in r[:3]) for r in runs]
    print(f"start + using + load\t{st.median(first):.3f}\t{min(first):.3f}\t{max(first):.3f}")
    tot = [sum(float(x[1]) for x in r[:-1]) for r in runs]
    print(f"all inputs\t{st.median(tot):.2f}\t{min(tot):.2f}\t{max(tot):.2f}")
P
} > $L/times.log 2>&1
for a in ours plain python; do for i in $(seq 1 $N); do echo "== $a run $i"; cat $X/$a-$i/s.tsv; done; done > $L/times-runs.tsv
cp $X/ours-1/s.log $L/session.log; cp $X/plain-1/s.log $L/plain.log; cp $X/python-1/s.log $L/python.log
cp $X/ours-trace/s.trace $L/session.trace; cp $X/ours-trace/s.tsv $L/session-trace.tsv
cat $L/times.log
