#!/bin/bash
# FT-L item 4 (E-588): G-4's loads remeasured on the heads (CLAUDE.md rule 5). Fresh processes, product setting,
# strict mode off, one thread (E-531's form), an image already written (a warm-up per environment first), a depot of its
# own. Rows: Dates alone (the plain baseline); `using TraitWorld` (E-516's load.jl); E-515's session (w134/plain.jl,
# upstream CSV and DataFrames compiled plainly) with the library loaded first and late; the loads of the ODE port, the
# forks and NetworkDynamics (load.jl). Two runs of each; then one load of the ODE port with the activation's parts.
#     tools-local/onnode.sh -c 4 -t 1:30:00 -- bash <this> <label> [julia tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; I=$H/..
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
LBL=$1; T=${2:-julia-next}; J=$W/$T/julia
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-e588-$1:$W/.julia-depot:
L=$H/logs/loads-$1.txt; CSV=$I/../interfaces/App/data/sample.csv
rev() { git -C $W/$1 rev-parse --short=10 HEAD; }
echo "# E-588 loads $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $T $(rev $T) TraitWorld $(rev TraitWorld) TraitDifferentialEquations $(rev TraitDifferentialEquations) forks $(rev forks) ndport $(rev ndport) experiments $(git -C $I rev-parse --short HEAD); product, strict off, -t 1" > $L
jl() { nice -n 10 $J -t 1 --startup-file=no "$@"; }
E_TW=$W/TraitWorld; E_LIB=$I/w134/env_lib; E_DEMO=$I/w134/env_demo; E_FORKS=$I/w134/env_forks; E_ND=$W/ndport/env_unified
for e in "$E_TW TraitWorld" "$E_LIB CSV,DataFrames,TraitWorld" "$E_DEMO TraitDifferentialEquations" "$E_FORKS CSV,DataFrames" "$E_ND NetworkDynamics"; do
  set -- $e; jl --project=$1 -e "using $2" > $H/logs/loads-$LBL-warm-$(basename $1).txt 2>&1 || echo "warm-up $2 failed" >> $L
done
for r in 1 2; do
  echo "## run $r, load $(cut -d' ' -f1 /proc/loadavg)" >> $L
  echo "Dates alone: $(jl -e 'print(round(1e3 * @elapsed(@eval using Dates); digits = 1), " ms")' 2>&1 | tail -1)" >> $L
  jl --project=$E_TW $I/w145/loads/load.jl walk TraitWorld 2>&1 | grep '^LOAD' >> $L
  for m in first late; do echo "session ($m):" >> $L; jl --project=$E_LIB $I/w134/plain.jl $CSV $m 2>&1 | grep -E "^(using|first work|ended by|work after)" | sed 's/^/  /' >> $L; done
  jl --project=$E_DEMO $I/w145/loads/load.jl walk TraitDifferentialEquations 2>&1 | grep '^LOAD' >> $L
  jl --project=$E_FORKS $I/w145/loads/load.jl walk CSV DataFrames 2>&1 | grep '^LOAD' >> $L
  jl --project=$E_ND $I/w145/loads/load.jl walk NetworkDynamics 2>&1 | grep '^LOAD' >> $L
done
echo "## the ODE port's load, the activation's parts (JULIA_MEMBERSHIP_REPLAY_LOG; the log's own cost is in the walks)" >> $L
JULIA_MEMBERSHIP_REPLAY_LOG=1 jl --project=$E_DEMO -e 'using TraitDifferentialEquations' 2>&1 | grep '^activation' | awk '{print "  " $0}' | sort -t= -k5 -n -r | head -12 >> $L
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
