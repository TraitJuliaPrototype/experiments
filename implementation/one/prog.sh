#!/bin/bash
# prog.jl over the programs, a process each: logs/prog/<name>.log     tools-local/onnode.sh -c 12 -m 120G -t 1:00:00 -- <this>
source "$(dirname "$0")/common.sh"; mkdir -p $AH/logs/prog; P=$ROOT/experiments/implementation; T=$(mktemp -d); cp $ROOT/work/*.csv $T; cd $T
run() { n=$1 p=$2; shift 2; { header; $J --project=$p $AH/prog.jl "$@"; } > $AH/logs/prog/$n.log 2>&1; }
for a in table report plot ode; do run $a $ROOT/work $P/w135/apps/$a.jl & done
run session $ROOT/work $P/sch/sessions/target.jl "7 the binary" &
MAINS=$(grep -o "^step_[a-z_0-9]*" $AH/steps.jl | sort -u | paste -sd,) run steps $ROOT/work $AH/steps.jl &
( source $AH/comp.sh; cd $T; run lab $PROJ $I/comp/plain/prog.jl ) &
wait; rm -rf $T; grep -H "^PROGRAM\|ERROR" $AH/logs/prog/*.log | cut -c1-300
