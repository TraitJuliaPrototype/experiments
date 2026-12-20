#!/bin/bash
# E-663: the library's image as users get it (SETTING=off: the bounds engine not compiled in) and with the engine compiled
# in (SETTING=on: its preference, the workload runs), each precompiled in a depot of its own (wt/ne4-depot-img-<setting>,
# the library's images emptied first): the precompile time and the files' sizes; then, in fresh processes on each image,
# the library's load and E-659's first native inference from the latest world (open issue 322's cost at load), three runs.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash wt/ne4-exp/implementation/ne4/image.sh <tag>
source "$(dirname "$0")/common.sh"; unset JULIA_TW_ENGINE JULIA_TW_PACKAGE_CHECK
tag=$1; L=$H/logs/image-$tag.txt
header > $L
for setting in off on; do
  SETTING=$setting source $H/common.sh
  D=$R/wt/ne4-depot-img-$setting; mkdir -p $D; rm -rf $D/compiled/v1.13/TraitWorld
  export JULIA_DEPOT_PATH=$D:$R/.julia-depot:
  s=$(date +%s.%N)
  nice -n 10 $J --project=$LIB -e 'Base.compilecache(Base.identify_package("TraitWorld"))' >> $L 2>&1
  echo "precompile TraitWorld ($setting): exit $?, $(echo "$(date +%s.%N) - $s" | bc) s" >> $L
  for f in $D/compiled/v1.13/TraitWorld/*; do echo "  $setting $(basename $f) $(stat -c %s $f) bytes" >> $L; done
done
for i in 1 2 3; do for setting in off on; do
  SETTING=$setting source $H/common.sh; export JULIA_DEPOT_PATH=$R/wt/ne4-depot-img-$setting:$R/.julia-depot:
  echo "worlds ($setting, run $i): $(nice -n 10 $J --project=$LIB $H/../ne-review/worlds.jl lib latest 2>&1 | grep '^worlds')" >> $L
  echo "engine compiled in ($setting): $($J --project=$LIB -e 'using TraitWorld; print(TraitWorld._BOUNDS_COMPILED, " ", isdefined(TraitWorld, :check_bounds))' 2>&1 | tail -1)" >> $L
done; done
echo "load after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
