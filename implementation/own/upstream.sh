#!/bin/bash
# upstream's packages on this stage's build: they load, with the library loaded before them too, and a small program with them prints the same; the methods that are by nobody's
# right (`_owned_or_julia`), by function, base against own: logs/upstream.log.      tools-local/onnode.sh -c 12 -m 60G -t 2:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/upstream.log; T=/p/tmp/$USER/tw/own/upstream; mkdir -p $T; rm -f $T/*
for a in base own; do ( A=$a; source $H/common.sh; upstream; header > $T/head-$a
  PA=$UP; export JULIA_LOAD_PATH="@:$LIB/..:@stdlib"
  $J --project=$PA -e 'using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5' > $T/pre-$a 2>&1
  $J --project=$PA $H/probes/upstream.jl none > $T/none-$a 2>&1; echo "exit $?" >> $T/none-$a
  $J --project=$PA $H/probes/upstream.jl first $LIB > $T/first-$a 2>&1; echo "exit $?" >> $T/first-$a ) & done; wait
{ cat $T/head-*; for k in none first; do for a in base own; do echo "== library $k, $a"; grep -v "^PIR" $T/$k-$a | tail -25; done; done
  echo "== methods by nobody's right: function, base, own"
  python3 -I - $T <<'P'
import sys,collections
C={a:collections.Counter() for a in('base','own')}; D={a:set() for a in C}
for a in C:
    for l in open(f"{sys.argv[1]}/first-{a}"):
        if l.startswith('PIR\t'):
            p=l.rstrip('\n').split('\t'); C[a][p[1]]+=1; D[a].add((p[1],p[2]))
for f in sorted(set(C['base'])|set(C['own'])):
    if C['base'][f]!=C['own'][f]: print(f"{f:30}{C['base'][f]:6}{C['own'][f]:6}")
print("in all", len(D['base']), len(D['own']), "only own:", len(D['own']-D['base']), "only base:", len(D['base']-D['own']))
for x in sorted(D['own']-D['base'])[:60]: print("  only own  ", *x)
for x in sorted(D['base']-D['own'])[:60]: print("  only base ", *x)
P
} > $L 2>&1; cat $L
