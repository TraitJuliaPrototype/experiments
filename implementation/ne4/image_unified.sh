#!/bin/bash
# E-663's control: TraitWorld `unified` (no bounds engine at all; the workspace's TraitWorld) on the same julia, its
# precompile and image in a depot of its own, and E-659's first native inference after its load, three runs.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash wt/ne4-exp/implementation/ne4/image_unified.sh <tag>
source "$(dirname "$0")/common.sh"; unset JULIA_TW_ENGINE JULIA_TW_PACKAGE_CHECK
LIB=$R/TraitWorld; SETTING=off; export JULIA_LOAD_PATH="@:@stdlib"
tag=$1; L=$H/logs/image-unified-$tag.txt; header > $L
D=$R/wt/ne4-depot-img-unified; mkdir -p $D; rm -rf $D/compiled/v1.13/TraitWorld
export JULIA_DEPOT_PATH=$D:$R/.julia-depot:
s=$(date +%s.%N)
nice -n 10 $J --project=$LIB -e 'Base.compilecache(Base.identify_package("TraitWorld"))' >> $L 2>&1
echo "precompile TraitWorld (unified): exit $?, $(echo "$(date +%s.%N) - $s" | bc) s" >> $L
for f in $D/compiled/v1.13/TraitWorld/*; do echo "  unified $(basename $f) $(stat -c %s $f) bytes" >> $L; done
for i in 1 2 3; do echo "worlds (unified, run $i): $(nice -n 10 $J --project=$LIB $H/../ne-review/worlds.jl lib latest 2>&1 | grep '^worlds')" >> $L; done
cat $L
