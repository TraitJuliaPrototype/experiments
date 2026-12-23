#!/bin/bash
# The demonstrators' environments precompiled with the library of a build (their modules' definitions run every hook):   demo.sh <new>
# log: logs/demo-<build>.log
source "$(dirname "$0")/env.sh"; b=$1; use $b
{ head_ $b; for e in demo nd; do
  case $e in demo) s=$R/experiments/implementation/w156/env_demo ;; *) s=$R/experiments/tools/oracles/env/$e ;; esac
  mkdir -p $DEP/env; [ -f $DEP/env/$e/Project.toml ] || python3 -I $R/experiments/implementation/w159/mkenv.py $s $DEP/env/$e $R/TraitWorld=$LIB > /dev/null
  echo "== $e"; $J --startup-file=no --project=$DEP/env/$e -e 'using Pkg; Pkg.precompile()' 2>&1 | grep -vE "^ +[0-9.]+ ms" | tail -40; done; } > $H/logs/demo-$b.log; tail -5 $H/logs/demo-$b.log
