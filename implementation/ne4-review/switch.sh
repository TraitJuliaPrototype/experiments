#!/bin/bash
# The review of ne4, question 5 (the switch and the preference), in order:
#   1. off: the library as users get it; check_bounds, bounds_engine!, JULIA_TW_ENGINE=bounds at a module's end;
#   2. the library's images by setting: on, off, on, each load timed (a compile shows as tens of seconds);
#   3. two packages' images written with the switch off (the present check at their ends; a fresh depot of their own
#      stacked on the reviewer's), loaded with the switch on; a downstream module; X16's later method after the load;
#   4. the same packages' images written with the switch on (another fresh depot).
#     tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/switch.sh <label>
source "$(dirname "$0")/common.sh"
label=$1
out=$H/logs/switch-$label.log
ENVP=$H/env-pkg
imgs() { ls $DEPOT/compiled/v1.13/TraitWorld/ 2>/dev/null | grep -c '\.ji$'; }
{ header
  echo "=== 1. off"
  export JULIA_LOAD_PATH="@:@stdlib"
  t0=$(date +%s.%N); $J --project=$LIB -e 'using TraitWorld'; echo "load (off) $(echo "$(date +%s.%N) - $t0" | bc) s; TraitWorld images: $(imgs)"
  JULIA_TW_ENGINE=bounds $J --project=$LIB $H/switch.jl off
  echo "=== 2. the setting on, off, on"
  for s in on off on; do
    if [ $s = on ]; then export JULIA_LOAD_PATH="@:$H/prefs-on:@stdlib"; else export JULIA_LOAD_PATH="@:@stdlib"; fi
    t0=$(date +%s.%N); $J --project=$LIB -e 'using TraitWorld; print("engine compiled in ", isdefined(TraitWorld, :Bounds))'; echo "; load ($s) $(echo "$(date +%s.%N) - $t0" | bc) s; TraitWorld images: $(imgs)"
  done
  echo "=== 3. images written with the switch off, loaded with it on"
  export JULIA_LOAD_PATH="@:$H/prefs-on:@stdlib"
  [ -f $ENVP/Manifest.toml ] || $J --project=$ENVP -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"), PackageSpec(path=\"$H/pkgs/Q4Pkg\"), PackageSpec(path=\"$H/pkgs/Q4Pkg2\")])" 2>&1 | tail -2
  D3=$R/wt/ne4r-depot-sw-$label-3; mkdir -p $D3
  JULIA_DEPOT_PATH=$D3:$DEPOT:$R/.julia-depot: $J --project=$ENVP -e 'using Q4Pkg, Q4Pkg2; println("precompiled with the switch off (the present check at their ends)")' 2>&1 | tail -2
  JULIA_DEPOT_PATH=$D3:$DEPOT:$R/.julia-depot: JULIA_TW_ENGINE=bounds $J --project=$ENVP $H/switch.jl load1
  echo "=== 4. images written with the switch on"
  D4=$R/wt/ne4r-depot-sw-$label-4; mkdir -p $D4
  JULIA_DEPOT_PATH=$D4:$DEPOT:$R/.julia-depot: JULIA_TW_ENGINE=bounds $J --project=$ENVP $H/switch.jl load2
  echo "exit $?"; } 2>&1 | filt > $out
