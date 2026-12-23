#!/bin/bash
# ne8 (E-721): when an image's kept verdict must not serve. Each arm writes KP's (and KV's) image in a fresh depot, then
# asks case `pass` in a new process with the engine on:
#   control   the image written with a control of the measurements on (FTA2_CONTROL=library, which no entry of KP meets): nothing kept
#   enginoff  the image written by the present check (the library without the engine): never loaded by the engine's library
#   changed   a dependency's source changed after the image was written: the image is written, and the package checked, again
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/settings.sh <label>
source "$(dirname "$0")/common.sh"
label=$1; out=$H/logs/settings-$label.log; E=$R/wt/ne8-depot-env-$label
[ -f $E/Manifest.toml ] || { mkdir -p $E; $J --project=$E -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"); [PackageSpec(path=joinpath(\"$H/pkgs\", p)) for p in readdir(\"$H/pkgs\")]])" 2>&1 | tail -1; }
on="@:$H/prefs-on:@stdlib"; off="@:@stdlib"
has='P = getglobal(Main, Symbol(ARGS[1])); println("  mark kept in the image: ", isdefined(P, :__tw_bounds_check__), "; the present check'"'"'s: ", isdefined(P, :__tw_check_passed__))'
D=$R/wt/ne8-depot-set-$label; rm -rf $D-*
imgs() { ls $1/compiled/v1.13/$2 2>/dev/null | grep -c '\.ji$'; }
{ header
  JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot: $J --project=$E -e "using TraitWorld"
  JULIA_LOAD_PATH=$off JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot: $J --project=$E -e "using TraitWorld"
  export JULIA_DEPOT_PATH=$D-control:$DEPOT:$R/.julia-depot:
  echo "== control"; FTA2_CONTROL=library $J --project=$E -e "using KP"; $J --project=$E -e "using KP; $has" KP; $J --project=$E $H/probe.jl pass
  export JULIA_DEPOT_PATH=$D-engineoff:$DEPOT:$R/.julia-depot:
  echo "== engineoff"; JULIA_LOAD_PATH=$off $J --project=$E -e "using KP; $has" KP; echo "  images of KP: $(imgs $D-engineoff KP)"
  $J --project=$E -e 'println("  the image serves the engine'"'"'s library: ", Base.isprecompiled(Base.identify_package("KP")))'
  $J --project=$E $H/probe.jl pass; echo "  images of KP: $(imgs $D-engineoff KP)"
  JULIA_LOAD_PATH=$off $J --project=$E $H/probe.jl pass
  export JULIA_DEPOT_PATH=$D-changed:$DEPOT:$R/.julia-depot:
  echo "== changed"; W=$D-changed-src; mkdir -p $W/env; cp -r $H/pkgs/KV $H/pkgs/KVUser $W/
  $J --project=$W/env -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"), PackageSpec(path=\"$W/KV\"), PackageSpec(path=\"$W/KVUser\")])" > /dev/null 2>&1
  $J --project=$W/env $H/probe.jl changed
  sed -i 's/= x + 1/= "changed"/' $W/KV/src/KV.jl
  $J --project=$W/env -e 'println("  after the change, the image serves: ", Base.isprecompiled(Base.identify_package("KVUser")))'
  $J --project=$W/env $H/probe.jl changed
  echo "exit $?"; } 2>&1 | filt | cut -c1-700 | tee $out
