#!/bin/bash
# the checkpoint's count (../engrev/checkpoint/run.sh) on this stage: the ports' six typed modules and comp's six packages, checked with the engine as it is (`read`) and
# without its reading of Julia's code at open values (`noread`); against the checkpoint's own logs, by entry.   V="read noread"; KIND="port comp"
#   tools-local/onnode.sh -c 12 -m 60G -t 1:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); export A=own ENGINE=on; source $H/common.sh; O=${OUT:-$S/passes}; mkdir -p $O; header > $O/head
C=$I/engrev/checkpoint
for v in ${V:-read noread}; do unset VARIANT; [ $v = noread ] && export VARIANT=noread
  [[ "${KIND:-port comp}" = *port* ]] && ( for m in TableCore CSVCore PlotCore Backend TraitArrayTools ODECore; do $J --project=$WORK $C/count.jl port $m > $O/port-$v-$m.log 2>&1 & done; wait )
  [[ "${KIND:-port comp}" = *comp* ]] && ( WC=$S/comp-work; [ -d $WC/env-real ] || { mkdir -p $WC; cp -r $W/turn-comp-work-turn/. $WC/; find $WC -name "*.toml" | xargs sed -i "s#wt/turn-tw#wt/own-tw#g; s#wt/turn-exp/#wt/own-exp/#g"; }
    export JULIA_LOAD_PATH="@:$I/ne10/prefs-on:$WC/env-real:@stdlib"
    for p in Uncertain RingBuffers SortedMaps Numerics TextTables Lab; do $J --project=$WC/env-typed-turn-tw $C/count.jl comp $p > $O/comp-$v-$p.log 2>&1 & done; wait )
done
grep -h "^MODULE\|^ERROR\|LoadError" $O/*.log | cut -c1-300
