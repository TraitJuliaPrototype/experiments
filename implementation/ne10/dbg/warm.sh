#!/bin/bash
# ne10: dbg/warm.jl $R/TraitTables/src/TableCore.jl in the cores' environment, through stage.sh's copy: full.sh <label> tablecore|odecore [pattern]
source "$(dirname "$0")/../common.sh"; l=$1; shift; R=$(cd $W/.. && pwd); D=$W/ne10-depot; E=$D/env-warm-$(basename $LIB)-$l; mkdir -p $E
cp $NH/../ne8/env/*.toml $E/; sed -i "s#/[^\"]*/wt/ne8-tw#$LIB#" $E/Manifest.toml
{ header; $J --project=$E $NH/dbg/warm.jl $R/TraitTables/src/TableCore.jl "$@"; echo "exit $?"; } > $NH/logs/warm-$l-$(basename $LIB).log 2>&1
