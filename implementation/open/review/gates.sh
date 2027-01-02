#!/bin/bash
# every gate that asks the library alone (`# project: TraitWorld`), a process each:   A=fix tools-local/onnode.sh -c 40 -m 200G -t 1:00:00 -- bash <this>     -> logs/gates-<arm>.txt
source "$(dirname "$0")/common.sh"; G=$(realpath $H/../../gates); O=$S/gates-$A; rm -rf $O; mkdir -p $O; export O J LIB
$J --project=$LIB -e 'using TraitWorld'
one() { g=$1; n=$(basename $g .jl); timeout 900 $J --depwarn=no --project=$LIB $g > $O/$n.log 2>&1; x=$?; echo "$n exit $x"; }; export -f one
{ header 2>/dev/null | grep ^node; grep -l "^# project: TraitWorld *$" $G/n*.jl | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c 'one {}' | sort; } > $H/logs/gates-$A.txt; grep -c "exit 0$" $H/logs/gates-$A.txt; grep "exit [1-9]" $H/logs/gates-$A.txt
