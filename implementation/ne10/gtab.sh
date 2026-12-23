#!/bin/bash
# ne10 (E-901): TableCore's and ODECore's precompile with the bounds engine's check, e5e2a9a's library and this stage's alternating
# on one node, each run a process of its own (../fts3/gt39.jl, as ../ne8b/gtab.sh).
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne10-exp/implementation/ne10/gtab.sh <label>
HH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$HH/../../.." && pwd); tag=$1
export JT=${JT:-$W/m391r-julia} LIB=$W/ne10-tw DB=$W/ne10-depot/gtab; mkdir -p $DB; source $HH/../ne8b/common.sh
filt() { grep -v "Detected access to binding\|Julia 1.12 has introduced\|may malfunction under Revise\|will error in future versions\|Add an appropriate .invokelatest\|To make this warning an error"; }
for r in 1 2 3 4; do for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do for v in ne10-base ne10-tw; do
  IFS=: read lab pkg mod <<< "$l"
  L=$W/$v; E=$DB/env-$v-$lab; mkdir -p $E
  cp $HH/../ft4/env-$lab/Project.toml $E/
  sed "s|/[^\"]*/wt/ft1-tw|$L|" $HH/../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
  { [ $r = 1 ] && header; JULIA_DEPOT_PATH=$DB/d-$v:$W/../.julia-depot: GT39_SEQ="$([ $r = 1 ] && echo 'false true' || echo true)" nice -n 10 $J --project=$E $HH/../fts3/gt39.jl $pkg $mod $v-$lab; } 2>&1 | filt | grep '^E-582\|^node\|^precompile\|^ERROR' | sed "s/^precompile/$v $mod precompile/"
done; done; done > $HH/logs/gtab-$tag.log 2>&1
