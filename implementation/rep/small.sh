#!/bin/bash
# rep: small.jl, engine on and off, the two libraries by turns
RH=$(cd "$(dirname "$0")" && pwd); W=$(cd $RH/../../.. && pwd)
for i in 0 1 2 3; do for S in on off; do for L in chk2-tw rep-tw; do ( export JT=$W/ops-julia2 LIB=$W/$L DB=$W/rep-depot-gates SETTING=$S; source $RH/../ne8b/common.sh; [ $i = 0 ] && header; x=$($J --project=$LIB $RH/small.jl 2>/dev/null); [ $i = 0 ] || echo "$L engine $S $x" ); done; done; done | tee $RH/logs/small.log
