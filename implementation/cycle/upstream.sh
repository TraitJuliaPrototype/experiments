#!/bin/bash
# finding 1002: what upstream's packages end of the code of the system image, in the product setting and under `all`; and what each keeps of its own images' code: logs/upstream-<A><-LABEL>.log
#   A=<arm> tools-local/onnode.sh -c 16 -m 80G -t 2:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/upstream-$A${LABEL:+-$LABEL}.log; E=$W/cycle-tmp/work-up-$A; mkdir -p $E; cp -n $R/wt/price-tmp/work-up-lab/*.toml $E/; X=$W/cycle-tmp/upstream; mkdir -p $X
export JULIA_DEPOT_PATH=${JULIA_DEPOT_PATH%%:*}:$R/wt/ux1-depot-plain:$R/.julia-depot: JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-8}; P="CSV DataFrames CairoMakie OrdinaryDiffEqTsit5"
{ header; for f in no all; do F=--compile-by-facts=$f; [ $A = plain ] && { F=; [ $f = all ] && continue; }; for i in 1 2; do $J $F --project=$E -e "using $(echo $P | tr ' ' ,)" 2>&1 | grep -i "error" | head -5; done
  echo "== --compile-by-facts=$f"; CAUSES=8 LIST=$X/$A-$f.list $J $F --project=$E $H/probes/ends.jl $P 2>&1 | cut -c1-420
  $J $F --project=$E $H/probes/holds.jl $P 2>&1 | cut -c1-300; done; } > $L; grep "ENDED\|^   of\|==\|HOLD" $L
