#!/bin/bash
# run.sh <label> <program.jl>...: each program built with --trim=safe on SIDE (mem | next), its binary against its session (../trim.jl); the log in logs/<label>-<side>.log
#   tools-local/onnode.sh -c 14 -t 1:00:00 -- env SIDE=mem bash wt/memrev-exp/implementation/mem/review/run.sh first <programs>
R=/p/projects/coen/julia-trait-bound; HERE=$R/wt/memrev-exp/implementation/mem/review
case ${SIDE:-mem} in mem) T=$R/wt/mem-julia; L=$R/wt/mem-tw;; next) T=$R/wt/price-lab; L=$R/wt/price-tw;; esac
export MEM_HERE=$HERE/.. JULIA_TREE=$T LIBRARY=$L DEPOT=$R/wt/memrev-depot-${SIDE:-mem} MEM=built
source $HERE/../env.sh; export BLOCKS=${BLOCKS:-}; export TMPDIR=$R/wt/memrev-tmp; label=$1; shift; F=(); for f in "$@"; do F+=("$(realpath $f)"); done
{ head_of; echo "DRIVER=${DRIVER:-} REPAIR=${REPAIR:-}"; $J --startup-file=no --project=$TWP -e 'using TraitWorld' 2>&1 | tail -2; $J --startup-file=no --project=$TWP $HERE/../trim.jl "${F[@]}" 2>&1; } > $HERE/logs/$label-${SIDE:-mem}${SUFFIX:-}.log
echo DONE >> $HERE/logs/$label-${SIDE:-mem}${SUFFIX:-}.log
