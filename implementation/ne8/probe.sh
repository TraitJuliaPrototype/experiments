#!/bin/bash
# ne8 (E-720): the probe table. The packages of pkgs/ are precompiled once into the arm's depot, then each case runs in a
# fresh process that loads them from their images.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/probe.sh <label> [cases…]
#     LIB=<TraitWorld tree> SETTING=on|off   the arm (off: the present check, the library as users get it)
#     FROM=source   the packages loaded from their source, each checked in the case's own process (the checking session):
#                   the library's image alone is in the depot (`--compiled-modules=existing`)
source "$(dirname "$0")/common.sh"
label=$1; shift
out=$H/logs/probe-$label.log
E=$R/wt/ne8-depot-env-$label; mkdir -p $E
export JULIA_DEPOT_PATH=$R/wt/ne8-depot-probe-$label:$DEPOT:$R/.julia-depot:
[ -f $E/Manifest.toml ] || $J --project=$E -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"); [PackageSpec(path=joinpath(\"$H/pkgs\", p)) for p in readdir(\"$H/pkgs\")]])" 2>&1 | tail -1
JX="$J"
{ header; echo "packages from ${FROM:-image}"
  JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot: $J --project=$E -e "using TraitWorld"
  if [ "${FROM:-image}" = source ]; then export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:; JX="$J --compiled-modules=existing"; else
  for p in KP KW KN KD KOBad KOFine KHash KHashBad KSum KC KC2 KCo KE KTrig KEdit KEditFine KTrig2 KTwo KFwd KB KCst KSpr; do timeout 600 $J --project=$E -e "using $p" 2>&1 | grep -v '^\s*$' | cut -c1-400 | head -${ERRLINES:-3}; done; fi
  for c in ${@:-$($J --project=$E $H/probe.jl list)}; do timeout 900 nice -n 10 $JX --project=$E $H/probe.jl $c 2>&1 | grep '^case\|^  kept\|^  (the\|^ERROR' | cut -c1-900; done
  echo "exit $?"; } 2>&1 | filt | tee $out
