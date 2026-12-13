#!/bin/bash
# FT-A1 (E-594): the loads timed once at the end, E-588's form: fresh processes, product setting, strict mode off, one
# thread, an image already written (a warm-up per environment), two runs each. Dates alone in the same job (the plain
# baseline). Under the switch (the build's default) and, as a control on the same build and images, the present walk
# (JULIA_MEMBERSHIP_MOVE1=0).
#     tools-local/onnode.sh -c 4 -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
JT=${JT:-wt/fta1-julia}; J=$R/$JT/julia; I=$R/experiments/implementation
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta1-depot}:$R/.julia-depot:
CSV=$R/experiments/interfaces/App/data/sample.csv
L=$H/logs/times-$label.txt
rev() { git -C $R/$1 log -1 --format=%h; }
echo "# E-594 times $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(rev $JT) TraitWorld $(rev wt/fta1-tw) TDE $(rev wt/fta1-tde) forks $(rev forks) ndport $(rev ndport); product, strict off, -t 1" > $L
jl() { nice -n 10 $J -t 1 --startup-file=no "$@"; }
for e in "$R/wt/fta1-tw TraitWorld" "$H/env-lib CSV,DataFrames,TraitWorld" "$H/env-demo TraitDifferentialEquations" "$H/env-forks CSV,DataFrames" "$H/env-nd NetworkDynamics"; do
  set -- $e; jl --project=$1 -e "using $2" > /dev/null 2>&1 || echo "warm-up $2 failed" >> $L
done
for m in 11 0; do
  export JULIA_MEMBERSHIP_MOVE1=$m
  for r in 1 2; do
    echo "## move1=$m run $r, load $(cut -d' ' -f1 /proc/loadavg)" >> $L
    echo "Dates alone: $(jl -e 'print(round(1e3 * @elapsed(@eval using Dates); digits = 1), " ms")' 2>&1 | tail -1)" >> $L
    jl --project=$R/wt/fta1-tw $I/w145/loads/load.jl walk TraitWorld 2>&1 | grep '^LOAD' >> $L
    echo "late:" >> $L; jl --project=$H/env-lib $I/w134/plain.jl $CSV late 2>&1 | grep -E "^(using|first work|ended by|work after)" | sed 's/^/  /' >> $L
    jl --project=$H/env-demo $I/w145/loads/load.jl walk TraitDifferentialEquations 2>&1 | grep '^LOAD' >> $L
    jl --project=$H/env-forks $I/w145/loads/load.jl walk CSV DataFrames 2>&1 | grep '^LOAD' >> $L
    jl --project=$H/env-nd $I/w145/loads/load.jl walk NetworkDynamics 2>&1 | grep '^LOAD' >> $L
  done
done
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
