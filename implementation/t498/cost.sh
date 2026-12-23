#!/bin/bash
# E-862: five runs of prog/cost.jl on each build, one after another, alternating      log: logs/cost.log
source "$(dirname "$0")/env.sh"; { for b in base fix; do use $b; head_ $b; JULIA_LOAD_PATH="$DEP/pkgs:@stdlib" $J --startup-file=no $H/prog/cost.jl > /dev/null; done
  for i in 1 2 3 4 5; do for b in base fix; do use $b; echo "$b  $(JULIA_LOAD_PATH="$DEP/pkgs:@stdlib" $J --startup-file=no $H/prog/cost.jl)"; done; done; } > $H/logs/cost.log 2>&1; cat $H/logs/cost.log
