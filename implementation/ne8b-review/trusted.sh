#!/bin/bash
# ne8b-review: trusted.jl on the packages table.sh left for this library   (LIB=…; after table.sh with the same LIB)
source "$(dirname "$0")/common.sh"; o=$H/logs/trusted-$(basename $LIB).log; header > $o
export JULIA_DEPOT_PATH=$DB/pkg-$ARM:$DEPOT:$R/.julia-depot:
timeout 600 $J --project=$DB/env-$ARM $H/trusted.jl >> $o 2>&1; echo "exit $?" >> $o
