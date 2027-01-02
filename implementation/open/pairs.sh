#!/bin/bash
# pairs.jl over the twelve modules: logs/pairs.log      A=open tools-local/onnode.sh -c 2 -m 20G -t 0:20:00 -- bash <this>
source "$(dirname "$0")/common.sh"; A=$A bash $H/prep.sh > /dev/null 2>&1
{ header; $J --project=$WORK $H/pairs.jl port TableCore,CSVCore,PlotCore,Backend,TraitArrayTools,ODECore
  comp_work; $J --project=$WC/env-typed-turn-tw $H/pairs.jl comp Uncertain,RingBuffers,SortedMaps,Numerics,TextTables,Lab; } 2>&1 | grep "^node\|^TIES\|^  \|ERROR" > $H/logs/pairs.log; cat $H/logs/pairs.log
