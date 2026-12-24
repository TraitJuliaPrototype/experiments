#!/bin/bash
# path.jl on a library, with the packages of the path at their merged heads (read only).
#     [LIB=wt/chk3-tw] tools-local/onnode.sh -c 4 -m 30G -t 40:00 -- bash wt/chk4-exp/implementation/chk4/path.sh <label> [module…]
export SETTING=on; source "$(dirname "$0")/common.sh"; l=$1; shift; L=$(basename $LIB); P=$DB/path-$L; mkdir -p $P; U=$R/wt/ux1-root/work
PORTS=${PORTS:-$R/wt/chk4-ports}   # (the four ports, at the heads that stage sch merged)
export JULIA_DEPOT_PATH=$DB/path-depot-$L:$R/.julia-depot:
sed "s#\"\.\./TraitWorld\"#\"$LIB\"#; s#\"\.\./Trait#\"$PORTS/Trait#" $U/Project.toml > $P/Project.toml; sed "s#\"\.\./TraitWorld\"#\"$LIB\"#; s#\"\.\./Trait#\"$PORTS/Trait#" $U/Manifest.toml > $P/Manifest.toml
cp $R/wt/ux1-root/work-on/LocalPreferences.toml $P/
o=$AH/logs/path-$l-$L.log; { header; for p in TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo "$p $(git -C $PORTS/$p rev-parse --short HEAD)"; done; $J ${JULIA_TC:+--trace-compile=$JULIA_TC --trace-compile-timing} --project=$P $AH/${PROG:-path.jl} "$@" 2>&1; echo "exit $?"; } > $o; grep "^MODULE\|^ERROR\|^exit" $o
