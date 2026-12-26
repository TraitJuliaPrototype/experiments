#!/bin/bash
# the reviewer's packages, a session and a trimmed program each (engrev/cases/three.sh): logs/case-<case>[-turn].log       [STAGE=turn] onnode.sh -c 12 … -- bash <this> <case ...>
source "$(dirname "$0")/common.sh"; X=; [ $STAGE = sole ] || X=-$STAGE
JULIA_NUM_PRECOMPILE_TASKS=4 $J --project=$ROOT/work -e 'using TraitTables' > /dev/null 2>&1        # (the library's image, once)
for c in "$@"; do bash $I/engrev/cases/three.sh $c > $AH/logs/case-$c$X.log 2>&1 & done; wait
