#!/bin/bash
# D1 (open issue 329): the engine keys every checked package's image through the library's preference. RS5's package
# (../ne4-review/pkgs/Q4Pkg: the present check accepts it, traits T-203; the bounds engine refuses it):
#   1. its image written with the setting off (the present check at its end), in a fresh depot of its own;
#   2. loaded in the same depot with the setting on: it must not load as passed (its image is keyed by the library's,
#      which the preference keys: the package is compiled again, and the bounds engine refuses it);
#   3. with the setting on and `bounds_engine!(false)` in the session: a precompile still checks with the engine.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne5-exp/implementation/ne5/switch.sh <label>
source "$(dirname "$0")/common.sh"
label=$1
out=$H/logs/switch-$label.log
ENVP=$H/env-pkg
D1=$R/wt/ne5-depot-sw-$label; rm -rf $D1; mkdir -p $D1
{ header
  export JULIA_DEPOT_PATH=$D1:$DEPOT:$R/.julia-depot:
  [ -f $ENVP/Manifest.toml ] || $J --project=$ENVP -e 'using Pkg; Pkg.instantiate()' 2>&1 | tail -2
  echo "=== 1. the setting off: the image written by the present check"
  export JULIA_LOAD_PATH="@:@stdlib"
  $J --project=$ENVP -e 'using TraitWorld, Q4Pkg; println("loaded; engine compiled in: ", isdefined(TraitWorld, :Bounds)); r = try Q4Pkg.rs5p(1, 2) catch e; sprint(showerror, e)[1:min(end, 80)] end; println("rs5p(1, 2): ", r)' 2>&1 | tail -3
  echo "Q4Pkg images: $(ls $D1/compiled/v1.13/Q4Pkg/ 2>/dev/null | grep -c '\.ji$')"
  echo "=== 2. the setting on, the same depot"
  export JULIA_LOAD_PATH="@:$H/prefs-on:@stdlib"
  $J --project=$ENVP -e 'using TraitWorld; println("engine compiled in: ", isdefined(TraitWorld, :Bounds)); try; @eval using Q4Pkg; println("LOADED Q4Pkg (wrong: an image the present check wrote, or a pass)"); catch e; println("not loaded: ", first(replace(sprint(showerror, e), r"\s+" => " "), 300)); end' 2>&1 | grep -E "BoundsCheckError|q4pkg|rs5p|not loaded|LOADED|engine compiled" | cut -c1-300 | head -8
  echo "Q4Pkg images: $(ls $D1/compiled/v1.13/Q4Pkg/ 2>/dev/null | grep -c '\.ji$')"
  echo "=== 3. the setting on, bounds_engine!(false) in the session: the precompile checks with the engine"
  rm -rf $D1/compiled/v1.13/Q4Pkg
  $J --project=$ENVP -e 'using TraitWorld; TraitWorld.bounds_engine!(false); try; @eval using Q4Pkg; println("LOADED Q4Pkg (wrong)"); catch e; println("not loaded: ", first(replace(sprint(showerror, e), r"\s+" => " "), 300)); end' 2>&1 | grep -E "BoundsCheckError|rs5p|not loaded|LOADED" | cut -c1-300 | head -6
  echo "exit $?"; } 2>&1 | filt > $out
cat $out
