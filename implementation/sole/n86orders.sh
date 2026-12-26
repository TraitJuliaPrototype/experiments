#!/bin/bash
# gate n86 with the matches of the compiler's lookups in orders that SEED draws (memr/n86seeds.jl), on one build: n86orders.sh <label> <seed...>; JT2=<another build>. logs/n86-order-<label>-<seed>.log
source "$(dirname "$0")/common.sh"; l=$1; shift
$J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for s in "$@"; do ( { header; export SEED=$s; time timeout ${TL:-900} $J --project=$LIB $I/memr/n86seeds.jl; echo "exit $?"; } > $AH/logs/n86-order-$l-$s.log 2>&1 ) & done; wait
