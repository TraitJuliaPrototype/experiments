#!/bin/bash
# rep: comp's program, each report timed; a profile; the methods compiled for the reports.   [LIB=wt/chk2-tw] tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash <this> <label>
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; arm typed; O=$LOGS/$1
{ header; $J --project=$PROJ -e 'using Lab' > /dev/null 2>&1
  $J --project=$PROJ $RH/reports.jl $O; PROFILE=1 $J --project=$PROJ $RH/reports.jl $TMPDIR/$1-prof
  $J --project=$PROJ --trace-compile=$O.trace --trace-compile-timing $RH/reports.jl $TMPDIR/$1-trace
} 2>&1 | tee $O.log
python3 $RH/split.py $TMPDIR/$1-prof.folded | tee $O.split
