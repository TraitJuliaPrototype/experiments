#!/bin/bash
# The review of m368: the single cases, one log for all.      singles.sh <build>...       Log: logs/singles-<build>.log
source "$(dirname "$0")/env.sh"
for b in "$@"; do use $b; { echo "# $(head_ $b)"; for p in small t495 t497 t498 t499 ttypes conv conv2 spec; do echo "== $p"; timeout 300 $J --startup-file=no $H/prog/$p.jl 2>&1 | grep -v "^ *@ \|^ *\[[0-9]*\] \|^Stacktrace" | cut -c1-300; done; } > $H/logs/singles-$b.log; done
for b in "$@"; do bash $H/img/run.sh $b; done > $H/logs/img-$(echo "$@" | tr ' ' -).log 2>&1
