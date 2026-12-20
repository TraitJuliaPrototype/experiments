#!/bin/bash
# E-656: the library's image with and without the bounds check's workload (JULIA_TW_NO_WORKLOAD=1), each precompiled in a
# depot of its own (wt/ne3-depot-img-<arm>, emptied first); its precompile time and its files' sizes; then probe.jl in a
# fresh process on each image (invalidations, the workload module's verdicts and its first call's compile time).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash wt/ne3-exp/implementation/ne3/image.sh <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true; unset JULIA_TW_ENGINE JULIA_TW_PACKAGE_CHECK
tag=$1; J=$R/wt/ne3-julia/julia; LIB=$R/wt/ne3-tw; L=$H/logs/image-$tag.txt
echo "# image $tag $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet || echo +dirty)" > $L
for arm in nowl wl; do
  D=$R/wt/ne3-depot-img-$arm; rm -rf $D/compiled/v1.13/TraitWorld
  [ $arm = nowl ] && export JULIA_TW_NO_WORKLOAD=1 || unset JULIA_TW_NO_WORKLOAD
  s=$(date +%s.%N)
  JULIA_DEPOT_PATH=$D:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$LIB -e 'Base.compilecache(Base.identify_package("TraitWorld"))' >> $L 2>&1
  echo "precompile TraitWorld ($arm): exit $?, $(echo "$(date +%s.%N) - $s" | bc) s" >> $L
  for f in $D/compiled/v1.13/TraitWorld/*; do echo "  $arm $(basename $f) $(stat -c %s $f) bytes" >> $L; done
done
unset JULIA_TW_NO_WORKLOAD
for arm in nowl wl; do
  echo "## probe ($arm)" >> $L
  JULIA_DEPOT_PATH=$R/wt/ne3-depot-img-$arm:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$LIB $H/probe.jl >> $L 2>&1
  echo "probe ($arm) exit $?" >> $L
done
cat $L
