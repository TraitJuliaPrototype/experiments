#!/bin/bash
# instructions (user) of loads, of 6000 definitions, and of a check of the target program: base and stage by turns.   tools-local/onnode.sh -c 2 -m 30G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/cost.log; : > $L; export JULIA_NUM_THREADS=1
arm() { export A=$1; source $H/common.sh; PJ="$J --project=$WORK"; PP="$J --project=$R/wt/ends-comp-work/env-real"; }
ALL="using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations"; PL="using OffsetArrays, DataStructures, IntervalSets, FillArrays"
DEFS='for i in 1:6000; Core.eval(Main, Meta.parse("pf$i(x::Int, y::Vector{T}) where {T} = x")); end'
# inference alone, on Base's own functions and on trait code: the same signatures on both arms, in a fresh interpreter
INF='const C = Base.Compiler; for r in 1:3, f in (sort, print, show, collect, map, filter, join, split, copy, push!, get, parse), m in methods(f); s = Base.unwrap_unionall(m.sig); Base.has_free_typevars(s) || !(m.sig isa DataType) || (try; C.typeinf_ext(C.NativeInterpreter(), C.specialize_method(m, m.sig, Core.svec()), C.SOURCE_MODE_ABI); catch; end); end'
for a in base stage; do ( arm $a; header >> $L; for i in 1 2; do $PJ -e "$ALL"; $PP -e "$PL"; done > /dev/null 2>&1 ); done
ins() { n=$1; shift; perf stat -r 5 -x, -e instructions:u -o $TMPDIR/ps-$A "$@" > /dev/null 2>&1; echo "$A	$n	$(grep instr $TMPDIR/ps-$A | awk -F, '{printf "%.3f G (+- %s)", $1/1e9, $4}')" >> $L; }
for a in base stage; do ( arm $a; ins "load nothing" $PJ -e nothing; ins "load TraitWorld" $PJ -e "using TraitWorld"; ins "load all ports" $PJ -e "$ALL"; ins "load four plain packages" $PP -e "$PL"
  ins "6000 plain definitions" $PJ -e "$DEFS"; ins "inference of Base's functions at their signatures" $PJ -e "$INF"; ins "the same with the ports loaded" $PJ -e "$ALL; $INF" ); done
awk -F'\t' '{split($3, x, " "); v[$2 "\t" $1] = x[1]; n[$2]} END {for (k in n) if (v[k "\tbase"] > 0) printf "SUM\t%s\t%s\t%s\t%+.2f %%\n", k, v[k "\tbase"], v[k "\tstage"], 100 * (v[k "\tstage"] / v[k "\tbase"] - 1)}' $L | sort >> $L; grep SUM $L
