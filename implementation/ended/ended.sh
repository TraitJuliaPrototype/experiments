#!/bin/bash
# ended.sh: how much compiled code a session ends, input by input (ended.jl). The complete target session with its builds (../sc2/sessions/schema.jl) in the product
# setting, `all` and "mixed" (../mixed/mixed.jl); upstream's (../arch/dossier/session-plain.jl) in these and in v1.13.2. One process each, side by side, each in a new directory.
#   tools-local/onnode.sh -c 24 -m 120G -t 0:40:00 -- bash <this>   (W=target: that session alone)
HM=$(cd "$(dirname "$0")" && pwd); P=$HM/../price; X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp/ended
one() { ( s=$1 v=$2; F=; export A=stage; case $v in plain) A=plain ;; all) F=--compile-by-facts=all ;; mixed) F="--compile-by-facts=all -L $HM/../mixed/mixed.jl" ;; esac
  source $P/common.sh; export TMPDIR=$X; w=$(mktemp -d -p $X $s-$v-XXXX); mkdir -p $w/s $w/sample
  if [ $s = target ]; then I=$HM/../sc2/sessions/schema.jl; WP=$WORK; cp $R/wt/whole-root/work/*.csv $w/; else I=$HM/../arch/dossier/session-plain.jl; WP=$R/wt/firstuse-tmp/boxed/work-$A
    export JULIA_DEPOT_PATH=$R/wt/firstuse-tmp/boxed/depot-$A:$R/wt/price-depot/$A-up:$R/wt/ux1-depot-plain:$R/.julia-depot:; cp $R/wt/ux1-root/work-plain/*.csv $w/; fi
  cd $w; { header; $J $F --project=$WP $HM/ended.jl $I; } > $HM/logs/$s-$v.log 2>&1 ); }
for s in ${W:-target upstream}; do for v in plain product all mixed; do [ $s$v = targetplain ] || one $s $v & done; done; wait
