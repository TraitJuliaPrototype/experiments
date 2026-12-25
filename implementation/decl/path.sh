#!/bin/bash
# path.jl on a library, with the packages of the path at their merged heads (read only).
#     [LIB=wt/sc2-tw] tools-local/onnode.sh -c 4 -m 30G -t 40:00 -- bash wt/decl-exp/implementation/decl/path.sh <label> [module…]
export SETTING=on; source "$(dirname "$0")/common.sh"; l=$1; shift; L=$(basename $LIB); T=$(basename $JT); P=$DB/path-$T-$L; mkdir -p $P; U=$R/wt/decl-root/work
PORTS=${PORTS:-$R/wt/decl-root}   # (the four ports, stage sc2.s heads, or decl.s)
export JULIA_DEPOT_PATH=$DB/path-depot-$T-$L:$R/.julia-depot:
sed "s#\"\.\./TraitWorld\"#\"$LIB\"#; s#\"\.\./Trait#\"$PORTS/Trait#" $U/Project.toml > $P/Project.toml; sed "s#\"\.\./TraitWorld\"#\"$LIB\"#; s#\"\.\./Trait#\"$PORTS/Trait#" $U/Manifest.toml > $P/Manifest.toml
cp $AH/prefs.toml $P/LocalPreferences.toml
o=$AH/logs/${PROG:-path.jl}-$l-$L.log; o=${o/.jl-/-}; { header; for p in TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo "$p $(git -C $PORTS/$p rev-parse --short HEAD)"; done; $J ${JULIA_TC:+--trace-compile=$JULIA_TC --trace-compile-timing} --project=$P $AH/${PROG:-path.jl} "$@" 2>&1; echo "exit $?"; } > $o; grep "^MODULE\|^ERROR\|^exit" $o
