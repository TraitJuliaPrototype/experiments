#!/bin/bash
# gate n86 where the compiler does not see a part of the answers the images hold (nostore.jl): one run per pair FRAC,SEED. logs/n86-<label>-<frac>-<seed>.log
source "$(dirname "$0")/common.sh"; l=$1; shift
$J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for p in "$@"; do ( export FRAC=${p%,*} SEED=${p#*,}; { header; time timeout ${TL:-900} $J --project=$LIB $AH/nostore.jl ${SCRIPT:-$I/gates/n86_base_declared.jl}; echo "exit $?"; } > $AH/logs/n86-$l-$FRAC-$SEED.log 2>&1 ) & done; wait
