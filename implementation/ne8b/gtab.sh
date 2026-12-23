#!/bin/bash
# ne8b (E-772): TableCore's and ODECore's precompile with the bounds engine's check, ne7's library (keeps nothing), ne8's
# and this stage's alternating on one node, each run a process of its own (../fts3/gt39.jl, as ../ne8/gtab.sh).
#     tools-local/onnode.sh -c 4 -t 1:30:00 -m 24G -- bash wt/ne8b-exp/implementation/ne8b/gtab.sh <label>
source "$(dirname "$0")/common.sh"
filt() { grep -v "Detected access to binding\|Julia 1.12 has introduced\|may malfunction under Revise\|will error in future versions\|Add an appropriate .invokelatest\|To make this warning an error"; }
tag=$1; D0=$R/wt/ne8b-depot
for r in 1 2 3 4; do for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do for v in ne7 ne8 ne8b; do
  IFS=: read lab pkg mod <<< "$l"
  LIB=$R/wt/$v-tw; E=$D0/env-gtab-$v-$lab; mkdir -p $E
  cp $H/../ft4/env-$lab/Project.toml $E/
  sed "s|/[^\"]*/wt/ft1-tw|$LIB|" $H/../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
  { [ $r = 1 ] && header; JULIA_DEPOT_PATH=$D0/gtab-$v:$R/.julia-depot: GT39_SEQ="$([ $r = 1 ] && echo 'false true' || echo true)" nice -n 10 $J --project=$E $H/../fts3/gt39.jl $pkg $mod $v-$lab; } 2>&1 | filt | grep '^E-582\|^node\|^precompile\|rror' | sed "s/^precompile/$v $mod precompile/"
done; done; done > $H/logs/gtab-$tag.log 2>&1
