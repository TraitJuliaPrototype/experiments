#!/bin/bash
# The port's own tests (test/runtests.jl, as the oracle `tde` runs them) on an arm: logs/tests-<arm>-<engine>.log
#     tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- env ARM=stage ENGINE=off bash <this>
source "$(dirname "$0")/common.sh"; o=$AH/logs/tests-$ARM-$ENGINE.log; T=$ROOT/TraitDifferentialEquations; header > $o
cd $T/test && $J --check-bounds=yes --project=$WORK -e 'include("runtests.jl"); println("TraitDifferentialEquations tests passed")' >> $o 2>&1; echo "exit $?" >> $o; tail -3 $o
