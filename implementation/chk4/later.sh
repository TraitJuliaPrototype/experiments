#!/bin/bash
# later.sh <label> [packages…] : later.jl for each package of comp, in its typed environment, JOBS side by side.   LIB= JT= WORK= DB= onnode.sh -c 8 -m 43G -t 60 -- bash <this> l1
H2=$(cd "$(dirname "$0")" && pwd); W=$(cd $H2/../../.. && pwd); l=$1; shift
export JT=${JT:-$W/chk4-julia} LIB=$(cd ${LIB:-$W/chk4-tw} && pwd) WORK=${WORK:-$W/chk4-comp-work} DB=${DB:-$W/chk4-comp-depot} LOGS=$H2/logs
source $H2/../comp/common.sh; python3 $H/setup.py $WORK $LIB > /dev/null; arm typed
for p in Numerics Lab TextTables; do $J --project=$PROJ -e "using TraitWorld, $p" > /dev/null 2>&1; done
[ $# = 0 ] && set -- RingBuffers SortedMaps Uncertain Numerics TextTables Lab
printf '%s\n' "$@" | xargs -P ${JOBS:-4} -I{} bash -c "$J --project=$PROJ $H2/../chk2/later.jl {} > $H2/logs/later-$l-$(basename $LIB)-{}.out 2>&1"
cd $H2/logs; for p in "$@"; do grep "^LATER\|^  ENDED\|^     \|^  CHANGED\|^ERROR" later-$l-$(basename $LIB)-$p.out; rm later-$l-$(basename $LIB)-$p.out; done > later-$l-$(basename $LIB).log
cat later-$l-$(basename $LIB).log
