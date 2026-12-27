#!/bin/bash
# Plain code before this stage and with it, and on v1.13.2: start, first use, run time; N runs by turns.    N=9 tools-local/onnode.sh -c 2 -m 16G -t 1:00:00 -- <this>      logs/plaincode.log
source "$(dirname "$0")/common.sh"; N=${N:-9}; unset JULIA_LOAD_PATH; export JULIA_DEPOT_PATH=$U/depot-plain:; mkdir -p $U/depot-plain; X=$U/plain; rm -rf $X; mkdir -p $X
A=(before opt vanilla); j() { case $1 in before) echo $R/wt/own-julia/julia ;; opt) echo $JT/julia ;; vanilla) echo $R/julia-vanilla/julia ;; esac; }
one() { local t0=$(date +%s%N); perf stat -x, -e instructions:u -o $X/p $(j $1) --startup-file=no "${@:3}" > $X/out-$2-$1 2>&1; local t1=$(date +%s%N); echo "$1	$2	$(( (t1 - t0) / 100000 ))	$(grep instr $X/p | cut -d, -f1)" >> $X/all; }
{ header; for i in $(seq 0 $N); do for a in ${A[@]}; do one $a start -e 1; one $a first $D/first.jl; done; [ $i = 0 ] && : > $X/all; done
python3 - $X/all <<'P'
import sys, statistics as st
d = {}
for l in open(sys.argv[1]):
    a, k, t, i = l.split("\t"); d.setdefault((k, a), []).append((int(t) / 10, int(i) / 1e6))
for (k, a), v in sorted(d.items()): print(f"{k}\t{a}\t{st.median(x[0] for x in v):.1f} ms (least {min(x[0] for x in v):.1f})\t{st.median(x[1] for x in v):.1f} M instructions")
P
cmp $X/out-first-before $X/out-first-opt && echo "first.jl prints the same before and with the stage"
for a in ${A[@]}; do $(j $a) --startup-file=no --trace-compile=$X/tc-$a $D/first.jl > /dev/null 2>&1; echo "first.jl compiles on $a: $(grep -c precompile $X/tc-$a) instances"; done
for i in 1 2 3; do for a in ${A[@]}; do $(j $a) --startup-file=no $D/plainrun.jl | sed "s/^/$a\t/" >> $X/run; done; done
python3 - $X/run <<'P'
import sys
d = {}; order = []
for l in open(sys.argv[1]):
    a, _, k, t = l.rstrip("\n").split("\t"); d.setdefault(k, {}).setdefault(a, []).append(float(t))
print("case (ns an element, the least of 3 processes)\tbefore\topt\tvanilla\topt/before")
for k, v in d.items(): b, o, w = (min(v[a]) for a in ("before", "opt", "vanilla")); print(f"{k}\t{b:.3g}\t{o:.3g}\t{w:.3g}\t{o / b:.2f}")
P
header; } > $L/plaincode.log 2>&1
