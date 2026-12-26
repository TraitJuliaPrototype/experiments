#!/bin/bash
# one or more gates under a time limit (TL s), each its own process: logs/<label>-<gate>.log       [STAGE=turn] onnode.sh … -- bash <this> <label> <gate …>
source "$(dirname "$0")/common.sh"; l=$1; shift; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for g in "$@"; do f=$(ls $I/gates/${g}_*.jl | head -1); ( { header; timeout ${TL:-900} $J --project=$LIB $f; echo "exit $?"; } > $AH/logs/$l-$g.log 2>&1 ) & done; wait
