#!/bin/bash
# prog/hang3.jl on both builds of the library, on the correction, and in julia alone (vanilla and next)     log: logs/hang3.log
source "$(dirname "$0")/env.sh"
{ for b in base fix new; do use $b; head_ $b; JULIA_LOAD_PATH="$DEP/pkgs:@stdlib" timeout -k 5 60 $J --startup-file=no $H/prog/hang3.jl 2>&1 | grep -v WARN | cut -c1-200 | head -20; done
  for j in $R/julia-vanilla $JT; do echo "# $j, no library"; timeout -k 5 60 $j/julia --startup-file=no $H/prog/hang3.jl plain 2>&1 | grep -v WARN| cut -c1-200 | head -20; done; } > $H/logs/hang3.log 2>&1
