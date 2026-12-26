#!/bin/bash
# check.sh <label> <programs>: check.jl on SIDE, four processes; the log in logs/<label>-<side>.log
R=/p/projects/coen/julia-trait-bound; HERE=$R/wt/memrev-exp/implementation/mem/review
case ${SIDE:-mem} in mem) T=$R/wt/mem-julia; L=$R/wt/mem-tw;; next) T=$R/wt/price-lab; L=$R/wt/price-tw;; esac
export MEM_HERE=$HERE/.. JULIA_TREE=$T LIBRARY=$L DEPOT=$R/wt/memrev-depot-${SIDE:-mem} MEM=built
source $HERE/../env.sh; export TMPDIR=$R/wt/memrev-tmp; label=$1; shift; O=$(mktemp -d)
$J --startup-file=no --project=$TWP -e 'using TraitWorld'; F=(); for f in "$@"; do F+=("$(realpath $f)"); done; N=${N:-4}
for i in $(seq 0 $((N-1))); do G=(); for ((k=i;k<${#F[@]};k+=N)); do G+=("${F[k]}"); done; $J --startup-file=no --project=$TWP $HERE/check.jl "${G[@]}" > $O/$i 2>&1 & done; wait
{ head_of; cat $O/* | grep "^CHECK\|^NOT" | sort; grep -L "^CHECK" $O/* | while read f; do tail -20 $f; done; echo DONE; } > $HERE/logs/$label-${SIDE:-mem}.log; rm -rf $O
