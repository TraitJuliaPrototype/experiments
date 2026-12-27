#!/bin/bash
# df.jl before this stage, with it and on v1.13.2, N processes by turns after one that is not counted     tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- <this>      logs/df.log
source "$(dirname "$0")/common.sh"; N=${N:-7}; W=$U/work-df; mkdir -p $W; for f in Project Manifest; do cp $U/work-test/$f.toml $W/; done; export JULIA_LOAD_PATH="@:@stdlib"
JL() { case $1 in before) echo $R/wt/own-julia/julia ;; opt) echo $JT/julia ;; vanilla) echo $R/julia-vanilla/julia ;; esac; }
one() { JULIA_DEPOT_PATH=$U/depot-df-$1:$R/.julia-depot: $(JL $1) --startup-file=no --project=$W "${@:2}" $D/df.jl; }
{ header; for a in before opt vanilla; do one $a > /dev/null 2>&1; one $a --trace-compile=$U/tc-df-$a > /dev/null 2>&1; done
for i in $(seq 1 $N); do for a in before opt vanilla; do one $a | sed "s/^/$a\t/"; done; done > $U/df.out
python3 - $U/df.out <<'P'
import sys, statistics as st
d = {}
for l in open(sys.argv[1]):
    x = l.rstrip("\n").split("\t"); d.setdefault(x[0], []).append([float(v) for v in x[2:]])
print("arm\tload ms\tfirst use ms\tcompiling ms\tof it again ms")
for a, v in d.items(): print(a + "\t" + "\t".join(f"{st.median(c):.0f}" for c in zip(*v)))
P
for a in before opt vanilla; do echo "$a compiles $(grep -c precompile $U/tc-df-$a) instances"; done; header; } > $L/df.log 2>&1
