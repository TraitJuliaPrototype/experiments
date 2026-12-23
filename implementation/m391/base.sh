#!/bin/bash
# m391 (E-847): Base's own test files of loading, precompilation and interrupts, over builds.   [BUILDS="next fix" FILES="loading precompile misc"] base.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; echo "# base | $(date -Is) $(hostname)" >> $log
for b in ${BUILDS:-next fix}; do for f in ${FILES:-loading precompile misc threads_exec}; do D=$R/wt/m391-depot/t-$b-$f; mkdir -p $D
  ( cd $D; o=$(env JULIA_DEPOT_PATH=$D: JULIA_CPU_THREADS=2 HOME=$D timeout -k 5 ${LIMIT:-1500} $(tree $b)/julia --startup-file=no -t 2 -e "Base.runtests([\"$f\"]; ncores = 1)" 2>&1); rc=$?; echo "$o" > $H/logs/base-$b-$f.txt
  echo "$b $f: exit $rc: $(echo "$o" | grep -aE '^Overall|^ *Overall|SUCCESS|FAILURE|^    [a-z_]+ +\|' | cut -c1-160 | tr '\n' ' ')" | tee -a $log ) & done; done; wait
