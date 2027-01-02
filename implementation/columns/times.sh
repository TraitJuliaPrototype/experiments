#!/bin/bash
# the check's time with `T` read open against the check as shipped, a process each, by turns, three rounds.   tools-local/onnode.sh -c 13 -m 70G -t 1:30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; header; O=$S/times; mkdir -p $O; rm -f $O/*
for i in 1 2 3; do for a in shipped open; do
  for m in TableCore CSVCore PlotCore Backend TraitArrayTools ODECore; do $J --project=$WORK $H/times.jl port $m $a $S/count > $O/$m-$a-$i 2> $O/err-$m & done
  ( comp_work; for p in Uncertain RingBuffers SortedMaps Numerics TextTables Lab; do $J --project=$WC/env-typed-turn-tw $H/times.jl comp $p $a $S/count > $O/$p-$a-$i 2> $O/err-$p & done; wait ); wait
done; done
cat $O/*-[123] | python3 -I -c '
import sys, collections
R = collections.defaultdict(list); E = {}
for l in sys.stdin:
    p = l.rstrip("\n").split("\t")
    if p[0] == "TIME": R[p[1], p[2]].append(float(p[6])); E[p[1], p[2]] = p[3:6]
print("| Module | Entries | read open | passes shipped | passes open | s shipped (least of 3) | s open | ratio |\n|---|---|---|---|---|---|---|---|"); S = [0, 0]
for m in sorted({k[0] for k in R}):
    a, b = min(R[m, "shipped"]), min(R[m, "open"]); S[0] += a; S[1] += b
    print("|", m, "|", E[m, "open"][0], "|", E[m, "open"][1], "|", E[m, "shipped"][2], "|", E[m, "open"][2], "|", a, R[m, "shipped"], "|", b, R[m, "open"], "|", round(b / a, 2), "|")
print("in all", round(S[0], 1), "s and", round(S[1], 1), "s: ratio", round(S[1] / S[0], 2))'
