#!/bin/bash
source "$(dirname "$0")/../common.sh"; for s in "$@"; do FILTER=1 $J --project=$LIB -t 1 $AH/gen.jl $s 1 show > $AH/logs/seed-$s-$ENGINE.log 2>&1 & done; wait
