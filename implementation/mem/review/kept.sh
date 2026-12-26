#!/bin/bash
# kept.sh <label> <seeds> <steps>: kept.jl on SIDE, a process a seed
R=/p/projects/coen/julia-trait-bound; HERE=$R/wt/memrev-exp/implementation/mem/review
case ${SIDE:-mem} in mem) T=$R/wt/mem-julia; L=$R/wt/mem-tw;; next) T=$R/wt/price-lab; L=$R/wt/price-tw;; esac
export MEM_HERE=$HERE/.. JULIA_TREE=$T LIBRARY=$L DEPOT=$R/wt/memrev-depot-${SIDE:-mem} MEM=built
source $HERE/../env.sh; export TMPDIR=$R/wt/memrev-tmp; O=$(mktemp -d)
for i in $(seq 1 $2); do timeout 1200 $J --startup-file=no --project=$TWP $HERE/${KJL:-kept.jl} $i $3 > $O/$i 2>&1 & done; wait
{ head_of; echo "FRESH=${FRESH:-}"; for i in $(seq 1 $2); do echo "## seed $i"; tail -n 25 $O/$i | cut -c1-900; done; echo DONE; } > $HERE/logs/$1-${SIDE:-mem}.log; rm -rf $O
