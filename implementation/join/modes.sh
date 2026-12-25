#!/bin/bash
# which mode line ODECore gets: `@trait_module` (join) or `@warn_not_fully_typed @trait_module check = bounds` (warn), engine on: the images' time, the check of a session, the
# solver's cases (../ode/time.jl) by turns; logs/modes.log      tools-local/onnode.sh -c 8 -m 40G -t 1:30:00 -- bash <this> [rounds]
H=$(cd "$(dirname "$0")" && pwd); F=$H/logs/modes.log; : > $F; export ENGINE=on DSET=modes
for a in join warn; do ( export STAGE=$a; source $H/common.sh; header >> $F; s=$(date +%s); JULIA_NUM_PRECOMPILE_TASKS=4 $J --project=$WORK -e 'using TraitDifferentialEquations' > $TMPDIR/modes-$a.pre 2>&1; echo "P $a precompiled in $(( $(date +%s) - s )) s; messages: $(grep -c 'Warning\|NotFullyTyped' $TMPDIR/modes-$a.pre)" >> $F; grep -A6 "Warning" $TMPDIR/modes-$a.pre | cut -c1-240 | head -12 >> $F ); done
for a in join warn; do ( export STAGE=$a; source $H/common.sh; $J --project=$WORK $H/path.jl ODECore 2>&1 | grep "^MODULE\|^ERROR" | sed "s/^/$a /" >> $F ); done
for i in $(seq ${1:-3}); do for a in $([ $((i % 2)) = 0 ] && echo warn join || echo join warn); do ( export STAGE=$a; source $H/common.sh; $J -t1 --project=$WORK $I/ode/time.jl 2>&1 | grep "^[TC] \|ERROR" | sed "s/^/$a $i /" >> $F ); done; done
cat $F
