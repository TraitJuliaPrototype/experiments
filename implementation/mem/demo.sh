#!/bin/bash
# demo.sh <MEM> [app ...]: the four demonstrators' programs (the oracle `mbuilds`) built with the trial; the table is logs/demo-<MEM>/mbuilds.txt
#   tools-local/onnode.sh -c 4 -m 40G -t 40:00 -- bash <here>/demo.sh pre
source "$(dirname "$0")/env.sh"; m=$1; shift; mode_of $m; export MEM_NAMES=1 DRIVER=$(driver_of) TW_ROOT=${ROOT:-$R}; O=$H/logs/demo-${ARM:-$m}; mkdir -p $O; rm -f $O/mbuilds.txt; head_of > $O/heads.txt
cd $R; bash experiments/tools/oracles/mbuilds.sh ${ROOT:-$R}/wt/$(basename $T) $O ${MEM_DB:-$R/wt/mem-depot}/$(basename $T) "$@"
for a in ${@:-table report plot ode}; do echo "== $a"; grep "^MEM|\|saturated:" $O/mbuilds/w166c-o-$a.build.log; done >> $O/mbuilds.txt; cat $O/mbuilds.txt | cut -c1-330
