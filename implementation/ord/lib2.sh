#!/bin/bash
# recursions.jl with the library loaded, its hook deciding; and lib.sh, on JT.
source "$(dirname "$0")/common.sh"; DB=$DB/$(basename $JT); arm typed; $J --project=$PROJ -e 'using TraitWorld; include(popfirst!(ARGS))' $D/recursions.jl 2>&1 | grep -v "^   *dynamic" > $LOGS/recursions-lib-$(basename $JT).log
