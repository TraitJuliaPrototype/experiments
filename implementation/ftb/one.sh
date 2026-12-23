#!/bin/bash
# one.sh <label> <julia tree> <app> <driver: plain|t> <variant> [perf] : one trimmed object, its phases timed (E-949)
source env.sh >/dev/null 2>&1; ulimit -c 0
R=$PWD; H=$R/wt/ftb; l=$1 T=$2 app=$3 dr=$4 v=$5 pf=${6:-}
J=$R/$T/julia; LIB=$R/$T/usr/lib; proj=$R/experiments/implementation/w156/env_demo
case $app in table) P="TraitWorld TraitCSV TraitTables";; ode) P="TraitWorld TraitDifferentialEquations";; hello) P="TraitWorld";; esac
DM=$H/depot-$l; mkdir -p $DM; B=$R/wt/b5s1m-depot-mb-table; [ $app = ode ] && B=$R/wt/b5s1m-depot-mb-ode
export JULIA_DEPOT_PATH=$DM:$B:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_NUM_PRECOMPILE_TASKS=4
L=$H/logs/$l.log; o=$(mktemp -d)
echo "# $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(git -C $T log -1 --format=%h) TraitWorld $(git -C TraitWorld log -1 --format=%h) app $app driver $dr variant $v $pf" > $L
if [ $dr = t ]; then $J -t1 -J $LIB/julia/sys.so --startup-file=no --project=$proj -e 'Base.Precompilation.precompilepkgs(String.(ARGS))' $P >> $L 2>&1; D=$H/src/tdriver.jl
else D=$R/$T/test/trimming/juliac-buildscript.jl; [ -f $D ] || D=$R/$T/contrib/juliac/juliac-buildscript.jl; fi
echo "images done" >> $L
export W197R_VARIANT=$v W197R_PKGS="$P" JULIA_IMAGE_TIMINGS=1
c=(nice -n 10 $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --project=$proj --output-o $o/o.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $D $R/experiments/implementation/w135/apps/$app.jl --output-exe true)
s=$(date +%s.%N)
if [ -n "$pf" ]; then perf record -F 199 -g -o $o/p "${c[@]}" >> $L 2>&1; else "${c[@]}" >> $L 2>&1; fi; rc=$?
e=$(date +%s.%N); echo "build: exit $rc after $(awk -v a=$s -v b=$e 'BEGIN{printf "%.1f",b-a}') s; errors $(grep -c '^Error #' $L)" >> $L
if [ -n "$pf" ]; then
  perf report -i $o/p --no-children -g none --percent-limit 0.3 --stdio 2>/dev/null > $H/logs/$l.self.txt
  perf report -i $o/p --children -g none --percent-limit 1 --stdio 2>/dev/null > $H/logs/$l.children.txt
  perf report -i $o/p --no-children -g none --sort dso --stdio 2>/dev/null > $H/logs/$l.dso.txt
fi
rm -rf "$o"; echo done >> $L
