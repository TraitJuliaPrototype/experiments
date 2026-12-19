#!/bin/bash
R=/p/projects/coen/julia-trait-bound; cd $R; source env.sh > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
L=$R/experiments/implementation/fta3b/logs/merge-smoke-m1-n110.log
echo "# n110 again after the gate's line fix $(date -Is) $(hostname) | julia-next $(git -C julia-next log -1 --format=%h) TraitWorld $(git -C TraitWorld log -1 --format=%h)" > $L
TW_ROOT=$R LIB=$R/TraitWorld bash $R/experiments/implementation/gates/run_all.sh $R/julia-next 'n110_*' >> $L 2>&1
grep -E "^(#|PASS|FAIL|gates:)" $L
