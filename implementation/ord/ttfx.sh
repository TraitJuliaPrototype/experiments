#!/bin/bash
# comp's program to its first result, and the six packages' compile into a new depot each time, on two trees by turns.   tools-local/onnode.sh -c 4 -m 30G -t 40:00 -- bash <this>
source "$(dirname "$0")/common.sh"; B=$DB; T="$R/wt/ftb-julia2 $R/wt/ord-julia"; N=$(mktemp -d $WORK/ttfx-XXXXXX)
{ header; for JT in $T; do DB=$B/ttfx-$(basename $JT); arm typed; $J --project=$PROJ -e "using TraitWorld" > /dev/null 2>&1; done
for i in 1 2 3; do for JT in $T; do DB=$B/ttfx-$(basename $JT); arm typed; export JULIA_DEPOT_PATH=$N/$(basename $JT)-$i:$JULIA_DEPOT_PATH
  s=$(date +%s.%N); $J --project=$PROJ -e "using Lab" > /dev/null 2>&1; e=$(date +%s.%N); echo "$(basename $JT)	PRECOMPILE of the six packages $(python3 -c "print(round($e-$s,1))") s"
  for q in 0 1; do echo "$(basename $JT)	quiet $q	$(QUIET=$q $J --project=$PROJ $C/ttfx.jl 2>/dev/null | grep TTFX)"; done; done; done; } > $LOGS/ttfx.log
