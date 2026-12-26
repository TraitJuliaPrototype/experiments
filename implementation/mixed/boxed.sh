#!/bin/bash
# boxed.sh: boxed.jl (small, real) and again.jl in v1.13.2, the product setting, `all` and "mixed", N processes each by turns; the arms' images first.
#   W="small real again" N=3 tools-local/onnode.sh -c 16 -m 80G -t 1:30:00 -- bash <this>
HM=$(cd "$(dirname "$0")" && pwd); P=$HM/../price; N=${N:-3}; X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp/boxed; mkdir -p $X/tmp $HM/logs
one() { ( w=$1 v=$2; F=; export A=stage; case $v in plain) A=plain ;; all) F=--compile-by-facts=all ;; mixed) F="--compile-by-facts=all -L $HM/mixed.jl" ;; esac
  source $P/common.sh; export TMPDIR=$X/tmp JULIA_LOAD_PATH="@:$HM:@stdlib" JULIA_NUM_PRECOMPILE_TASKS=8
  U=$A-up; export JULIA_DEPOT_PATH=$X/depot-$A:$R/wt/price-depot/$U:$R/wt/ux1-depot-plain:$R/.julia-depot:; W0=$X/work-$A; [ -e $W0 ] || { mkdir -p $W0; cp $R/wt/ux1-root/work-plain/*.toml $W0/; }
  S=$HM/boxed.jl; [ $w = again ] && S=$HM/again.jl; [ $3 = 1 ] && header; timeout 1200 $J $F --project=$W0 $S $w 2>&1 | grep -v 'Precompiling\|precompiled' > $X/$w-$v-$3.out ); }
# (the packages' images of each setting, before the runs)
for w in ${W:-small real again}; do L=$HM/logs/boxed-$w.log; { for v in plain product all mixed; do one $w $v 0; done
for i in $(seq 1 $N); do for v in plain product all mixed; do one $w $v $i; done; done
for v in plain product all mixed; do for i in $(seq 1 $N); do sed "s/^/$v $i\t/" $X/$w-$v-$i.out; done; done; cat /proc/loadavg; } > $L 2>&1 & done; wait
