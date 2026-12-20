#!/bin/bash
# Question 6: "not yet" in an image's path. Row Q7's package (pkgs/R5NYPkg, refused only as "not yet") precompiled in a
# fresh depot with the engine compiled in (the engine of every module's end): no image may be written, and `using`
# must fail; a second `using` in a new process must not load it either (no image served).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne5r-exp/implementation/ne5-review/notyet.sh <label>
source "$(dirname "$0")/common.sh"
label=$1
out=$H/logs/notyet-$label.log
D1=$R/wt/ne5r-depot-ny-$label; rm -rf $D1; mkdir -p $D1
export JULIA_DEPOT_PATH=$D1:$DEPOT:$R/.julia-depot:
{ header
  for i in 1 2; do
    echo "=== process $i: using R5NYPkg"
    $J --project=$H/env-ny -e 'using TraitWorld; println("engine compiled in: ", isdefined(TraitWorld, :Bounds)); try; @eval using R5NYPkg; println("LOADED R5NYPkg (wrong)"); catch e; println("not loaded: ", first(replace(sprint(showerror, e), r"\s+" => " "), 400)); end' 2>&1 | grep -E "BoundsCheckError|not loaded|LOADED|engine compiled|notyet" | cut -c1-400 | head -6
    echo "R5NYPkg images: $(ls $D1/compiled/v1.13/R5NYPkg/ 2>/dev/null | grep -c '\.ji$')"
  done
  echo "exit 0"; } 2>&1 | filt > $out
cat $out
