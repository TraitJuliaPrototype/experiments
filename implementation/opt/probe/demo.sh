#!/bin/bash
# The demonstration session (../../sch/sessions/target.jl) at a real prompt, before this stage (ref.sh's trees, the schema with `Union{Missing, Float64}`) and with it, by turns, N runs of each after one that is
# not counted; then the binaries' output, byte for byte.      N=5 tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- <this>        logs/demo.log
source "$(dirname "$0")/common.sh"; I=$D/../..; N=${N:-5}; X=$U/demo; rm -rf $X; mkdir -p $X
sed 's/conc::Option{Float64}/conc::Union{Missing, Float64}/' $I/sch/sessions/target.jl > $X/before.jl; cp $I/sch/sessions/target.jl $X/opt.jl
arm() { if [ $1 = before ]; then JL=$R/wt/own-julia/julia E=$U/work-ref DP=$U/depot-ref; else JL=$JT/julia E=$ROOT/work DP=$U/depot; fi; }
run() { ( arm $1; w=$X/$1; mkdir -p $w; if [ $1 = before ]; then cp $E/*.toml $w/; else sed "s#\"\.\./#\"$ROOT/#" $E/Project.toml > $w/Project.toml; sed "s#\"\.\./#\"$ROOT/#" $E/Manifest.toml > $w/Manifest.toml; fi; cp $I/ux1/data/*.csv $w/; cd $w; rm -f trace decay
  export JULIA_DEPOT_PATH=$DP:$R/.julia-depot:; python3 $I/sch/prompt.py --log $2.log --tsv $2.tsv --trace trace $X/$1.jl -- perf stat -x, -e instructions:u -o $2.perf $JL --startup-file=no --banner=no --history-file=no --project=. --trace-compile=trace --trace-compile-timing > /dev/null 2> $2.err; cp trace $2.trace ); }
{ header; run before 0; run opt 0; for i in $(seq 1 $N); do run before $i; run opt $i; done
python3 - $X $N <<'P'
import sys, statistics as st
X, N = sys.argv[1], int(sys.argv[2]); rows = {}
for a in ("before", "opt"):
    for i in range(1, N + 1):
        for k, l in enumerate(open(f"{X}/{a}/{i}.tsv").read().splitlines()[1:]):
            n, s, c, stt = l.split("\t"); rows.setdefault((k, n), {}).setdefault(a, []).append((float(s), int(c), stt))
print("input\tbefore s\topt s\tcompiled before\tcompiled opt\tstatus")
tot = {"before": 0, "opt": 0}; comp = dict(tot)
for (k, n), d in rows.items():
    m = {a: st.median(x[0] for x in d.get(a, [(0, 0, "none")])) for a in tot}
    c = {a: d.get(a, [(0, 0, "none")])[0][1] for a in tot}
    for a in tot: tot[a] += m[a]; comp[a] += c[a]
    print(f"{n}\t{m['before']:.3f}\t{m['opt']:.3f}\t{c['before']}\t{c['opt']}\t{d.get('before', [(0, 0, 'none')])[0][2]} / {d.get('opt', [(0, 0, 'none')])[0][2]}")
print(f"SUM of the medians\t{tot['before']:.2f}\t{tot['opt']:.2f}\t{comp['before']}\t{comp['opt']}")
P
for a in before opt; do for i in $(seq 1 $N); do echo "$a run $i: $(awk -F'\t' 'NR > 1 {s += $2} END {printf "%.2f s", s}' $X/$a/$i.tsv), $(grep instr $X/$a/$i.perf | awk -F, '{printf "%.1f G instructions", $1 / 1e9}')"; done; done
for a in before opt; do ls -l $X/$a/decay* | awk '{print $5, $9}'; done
for f in visit1 visit2 full wrong wrongtype none; do for a in before opt; do (cd $X/$a; ./decay $f.csv > $f.out 2>&1; echo "exit $?" >> $f.out; cp hist.png $f-hist.png 2> /dev/null; cp fit.png $f-fit.png 2> /dev/null); done
  for x in $f.out $f-hist.png $f-fit.png; do cmp $X/before/$x $X/opt/$x && echo "$x: the same before and with the stage"; done; cat $X/opt/$f.out; done
header; } > $L/demo.log 2>&1; tail -5 $L/demo.log
