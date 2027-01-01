#!/bin/bash
# The trial of the brief: the stage beside `result-nocheck` (the stage's library without the check of a pattern's member at its first use; the runtime's hook is not set): the messages, the first call,
# the first calls of speed.jl, the library's tests; GATES=1: every gate too, to gates-nocheck.log.   N=5 tools-local/onnode.sh -c 12 -m 60G -t 1:00:00 -- bash <this>     logs/nocheck.log
source "$(dirname "$0")/common.sh"; N=${N:-5}; P=$D; X=$(mktemp -d -p $TMPDIR); NR=$U/nocheck-root; A=$JULIA_DEPOT_PATH
mkdir -p $NR; for f in $ROOT/* ; do b=$(basename $f); [ $b = TraitWorld ] || ln -sfn $f $NR/$b; done; ln -sfn $R/wt/result-nocheck-tw $NR/TraitWorld; mkdir -p $NR/work; cp $ROOT/work/*.toml $NR/work/
arm() { if [ $1 = nocheck ]; then export ROOT=$NR TW_ROOT=$NR JULIA_DEPOT_PATH=$U/depot-nocheck:$R/.julia-depot:; else export ROOT=$R/wt/result-root TW_ROOT=$R/wt/result-root JULIA_DEPOT_PATH=$A; fi; }
for a in result nocheck; do ( arm $a; echo "== $a"; header; $J --project=$ROOT/work -e 'using TraitWorld, TraitTables, TraitDifferentialEquations; println(pathof(TraitWorld))' ) > $X/h-$a 2>&1 & done; wait
for a in result nocheck; do ( arm $a; $J --project=$ROOT/TraitWorld $P/firstuse.jl > $X/m-$a 2>&1 ) & done; wait
for i in $(seq $N); do for a in result nocheck; do ( arm $a; { $J --project=$ROOT/TraitWorld $P/firstcall.jl; $J --project=$ROOT/work $P/speed.jl; } 2>&1 | grep "^CASE.*first" | sed "s/^CASE/$a/" >> $X/t ); done; done
t1() { f=$1; timeout 1500 $J --project=$ROOT/TraitWorld -e 'using Test; @testset "all" begin include(ARGS[1]) end' $ROOT/TraitWorld/test/$f > $X/lib-$f.log 2>&1 < /dev/null && echo "pass $f" || echo "FAIL $f"; }; export -f t1; export J X
( arm nocheck; grep -oE '"[a-z_]+\.jl"' $ROOT/TraitWorld/test/runtests.jl | tr -d '"' | xargs -P 6 -L 1 bash -c 't1 "$@"' _ > $X/lib )
mkdir -p $U/nocheck; cp $X/lib-*.log $U/nocheck/
{ cat $X/h-result $X/h-nocheck; python3 - $X <<'Q'
import sys
X = sys.argv[1]; d = {}
for a in ("result", "nocheck"):
    for l in open(f"{X}/m-{a}"):
        p = l.rstrip("\n").split("\t", 2)
        if p[0] == "CASE": d.setdefault(p[1], {})[a] = p[2]
for k, v in d.items(): print(f"* {k}\n    with the check:    {v.get('result')}\n    without the check: {v.get('nocheck')}")
t = {}
for l in open(f"{X}/t"): a, k, v = l.rstrip("\n").split("\t"); t.setdefault(k, {}).setdefault(a, []).append(float(v))
print("case (the least of the processes)\twith\twithout")
for k, v in t.items(): print(k, min(v.get("result", [-1])), min(v.get("nocheck", [-1])), sep="\t")
Q
echo "the library's tests without the check: $(grep -c ^pass $X/lib) pass, $(grep -c ^FAIL $X/lib) fail: $(grep ^FAIL $X/lib | cut -c6- | sort | tr '\n' ' ')"; } 2>&1 | tee $L/nocheck.log; rm -rf $X
[ "${GATES:-0}" = 1 ] && ( export A=nocheck ROOT=$NR DEPOT=$U/depot-nocheck PAR=16; unset JULIA_DEPOT_PATH; cd $P && bash gates.sh n ); exit 0
