#!/bin/bash
# W-194 review (item 2): the ODE program's trimmed build on the fix (../w166/build_c.sh, as ../w194/mbuilds.sh runs it),
# with the closed build's report and the driver drv/ (every named instance printed), in the review's own depot.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- bash <this> [label] [julia tree]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=${1:-fix}; T=${2:-wt/w194-julia}
export JULIA_PKG_OFFLINE=true JULIA_NAMED_INSTANCES_REPORT=1 JULIA_CLOSED_BUILD_REPORT=1
O=$(mktemp -d); export RV_BUILDSCRIPT=$R/$T/test/trimming/juliac-buildscript.jl
JULIA_TREE=$T DEPOT=$R/wt/w194-review-depot/mb-$label TW=TraitWorld NAME=rv-$label-ode LOGDIR=$H/logs OUTDIR=$O DRIVER=$H/drv \
  bash $R/experiments/implementation/w166/build_c.sh ode $R/experiments/implementation/w156/env_demo
rm -rf $O
B=$H/logs/w166c-rv-$label-ode.build.log
grep -E "^(QUEUE|images|object|link|closed build:)|^  instances|^Error #" $B | cut -c1-200
echo "named lines: $(grep -c '^  NAMED' $B)"
