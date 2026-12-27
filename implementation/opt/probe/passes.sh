#!/bin/bash
# The check of the ports' six typed modules and comp's six packages (../../engrev/checkpoint/count.jl), before this stage and with it: verdict, seconds, and the calls read from Julia's code.
#   tools-local/onnode.sh -c 12 -m 100G -t 1:30:00 -- <this>        logs/passes.log
H=$(cd "$(dirname "$0")" && pwd); source $H/common.sh; O=$U/passes; rm -rf $O; mkdir -p $O; C=$D/../../engrev/checkpoint
for a in before opt; do [ $a = before ] && { run="bash $H/ref.sh"; tw=$R/TraitWorld ex=$R/experiments; } || { run="bash $H/j.sh"; tw=$R/wt/opt-tw ex=$R/wt/opt-exp; }
  W=$O/comp-$a; cp -r $R/wt/turn-comp-work-turn $W; find $W -name "*.toml" | xargs sed -i "s#/[^\"]*wt/turn-tw#$tw#g; s#/[^\"]*wt/turn-exp#$ex#g; s#\"[^\"]*wt/turn-tw#\"$tw#g; s#\"[^\"]*wt/turn-exp#\"$ex#g"
  ( unset P; for m in TableCore CSVCore PlotCore Backend TraitArrayTools ODECore; do $run $C/count.jl port $m > $O/port-$m-$a.log 2>&1 & done; wait )
  ( export P=$W/env-typed-turn-tw JULIA_LOAD_PATH="@:$W/env-real:@stdlib" LP=1; for p in Uncertain RingBuffers SortedMaps Numerics TextTables Lab; do $run $C/count.jl comp $p > $O/comp-$p-$a.log 2>&1 & done; wait )
done
{ header; for f in $O/*-before.log; do k=$(basename $f -before.log); for a in before opt; do echo "$k	$a	$(grep -h '^MODULE' $O/$k-$a.log | cut -f4-)	residual calls $(grep -c '^R' $O/$k-$a.log)	$(grep -m1 'LoadError\|^ERROR' $O/$k-$a.log | cut -c1-200)"; done
  diff <(grep '^V' $f | cut -f4- | sort) <(grep '^V' $O/$k-opt.log | cut -f4- | sort) > /dev/null && echo "$k	entries' verdicts and records are the same"; done; header; } > $L/passes.log 2>&1
