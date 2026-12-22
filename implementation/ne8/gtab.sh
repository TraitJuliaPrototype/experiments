#!/bin/bash
# ne8 (E-723): TableCore's and ODECore's precompile with the bounds engine's check, ne7 (fcf25c3) and this stage
# alternating on one node, each run a process of its own (../fts3/gt39.jl: warn mode by JULIA_TW_PACKAGE_CHECK).
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/gtab.sh <label>
source "$(dirname "$0")/common.sh"
tag=$1
for r in 1 2 3; do for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do for v in ne7 ne8; do
  IFS=: read lab pkg mod <<< "$l"
  LIB=$R/wt/$v-tw; E=$R/wt/ne8-depot-env-gtab-$v-$lab; mkdir -p $E
  cp $H/../ft4/env-$lab/Project.toml $E/
  sed "s|/[^\"]*/wt/ft1-tw|$LIB|" $H/../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
  { [ $r = 1 ] && header; JULIA_DEPOT_PATH=$R/wt/ne8-depot-gtab-$v:$R/.julia-depot: GT39_SEQ="$([ $r = 1 ] && echo 'false true' || echo true)" nice -n 10 $J --project=$E $H/../fts3/gt39.jl $pkg $mod $v-$lab; } 2>&1 | filt | grep '^E-582\|^node\|^precompile\|rror' | sed "s/^precompile/$v $mod precompile/"
done; done; done > $H/logs/gtab-$tag.log 2>&1
