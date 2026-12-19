#!/bin/bash
# debug (f294 after its review): n74cb.sh (gate n74's ODE program with callbacks: the verifier's faults with the record on
# and off, the chain) and n74codes.sh (the check's code instances), then s4s.jl, on a julia tree with a depot.
#     bash debug/n74cb2.sh <julia tree> <depot> <label>
H=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound
bash $H/n74cb.sh $1 $2 $3 > $H/../logs/debug-n74cb-$3.log 2>&1
bash $H/n74codes.sh $1 $2 $3 > $H/../logs/debug-n74codes-$3.out 2>&1
source $R/env.sh > /dev/null 2>&1; export JULIA_DEPOT_PATH=$R/$2:$R/.julia-depot:
nice -n 10 $R/$1/julia --startup-file=no $H/s4s.jl > $H/../logs/debug-s4s-$3.log 2>&1
grep -E "^PAD" $H/../logs/debug-n74cb-$3.log | cut -c1-200; cat $H/../logs/debug-n74codes-$3.out; cat $H/../logs/debug-s4s-$3.log
