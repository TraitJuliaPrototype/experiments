#!/bin/bash
# what a warm check compiles: warm.jl with --trace-compile, counted
source "$(dirname "$0")/../common.sh"; l=$1; shift; R=$(cd $W/.. && pwd); D=$W/ne10-depot; E=$D/env-warm-$(basename $LIB)-$l; mkdir -p $E
cp $NH/../ne8/env/*.toml $E/; sed -i "s#/[^\"]*/wt/ne8-tw#$LIB#" $E/Manifest.toml
{ header; $J --trace-compile=$E/tc.txt --project=$E $NH/dbg/warm.jl $R/TraitTables/src/TableCore.jl "$@" | grep ^warm; sort $E/tc.txt | uniq -c | sort -rn | head -20 | cut -c1-400; echo "exit $?"; } > $NH/logs/tracec-$l-$(basename $LIB).log 2>&1
