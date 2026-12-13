#!/bin/bash
# cachecheck at the end of: R11 (image, session), E-515's late session, the ODE program run then TraitTables and TraitCSV
# loaded. One job.     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label> [julia tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; I=$H/../../implementation
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-load-julia}; J=$W/$T/julia; mkdir -p $H/logs; L=$H/logs/cachecheck-$1.txt
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-cachecheck-$1:$W/.julia-depot:
echo "# cachecheck $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $T $(git -C $W/$T rev-parse --short=10 HEAD)$(git -C $W/$T diff --quiet || echo +dirty)" > $L
CC="include(\"$H/cachecheck.jl\"); ccres = cachecheck(); println(\"CACHECHECK \", ccres)"
R=$I/ftl-load-review; P=$I
nice -n 10 $J --startup-file=no --project=$P -e 'push!(LOAD_PATH, joinpath(ARGS[1], "pkgs")); using RD, RDn, RAn' $R > /dev/null 2>&1
for m in image session; do echo "## R11 $m" >> $L; nice -n 10 $J --startup-file=no --project=$P -e "include(\"$R/r11.jl\"); $CC" $m 2>&1 | grep -E "^(R11|CACHECHECK|  stale)" >> $L; done
E_LIB=$I/w134/env_lib; CSV=$I/../interfaces/App/data/sample.csv
nice -n 10 $J --startup-file=no --project=$E_LIB -e 'using CSV, DataFrames, TraitWorld' > /dev/null 2>&1
echo "## the late session (E-515's work, then the library)" >> $L
nice -n 10 $J --startup-file=no --project=$E_LIB -e "include(popfirst!(ARGS)); $CC" $I/w134/plain.jl $CSV late 2>&1 | grep -E "^(using TraitWorld|CACHECHECK|  stale)" | head -40 >> $L
E_DEMO=$I/w134/env_demo
nice -n 10 $J --startup-file=no --project=$E_DEMO -e 'using TraitDifferentialEquations, TraitTables, TraitCSV' > /dev/null 2>&1
echo "## the ODE program, then TraitTables and TraitCSV loaded" >> $L
D=$(mktemp -d); (cd $D && nice -n 10 $J --startup-file=no --project=$E_DEMO -e "include(popfirst!(ARGS)); main(String[]); @eval using TraitTables, TraitCSV; $CC; exit(0)" $I/w135/apps/ode.jl 2>&1 | grep -E "^(CACHECHECK|  stale)" | head -40 >> $L); rm -rf $D
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
