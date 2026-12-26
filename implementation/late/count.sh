#!/bin/bash
# finding 1018, the two directions by counts, in a runtime with probes/count.patch (a build of its own, not the stage's): of the calls at a set that an insertion leaves, those it would end with each set taken as `Any` (direction A), and the pairs it records (B).
#   tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this> > logs/counts.log
H=$(cd "$(dirname "$0")" && pwd); export A=late; source $H/common.sh; header
PORTS="using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations"
for f in "" --compile-by-facts=all; do for e in "using TraitWorld" "$PORTS"; do echo "${f:-product}	$e	$($J $f --project=$WORK -e "$e" 2>&1 | grep COUNT | tail -1)"; done
( upstream; cp $UP/*.csv $TMPDIR/ 2>/dev/null; cd $UP; echo "${f:-product}	upstream's session	$($J $f --project=$UP -e "include(\"$H/../arch/dossier/session-plain.jl\")" 2>&1 | grep COUNT | tail -1)" ); 
echo "${f:-product}	random programs 1 to 5	$($J $f --project=$LIB $H/late.jl session 1 5 2>&1 | grep COUNT | tail -1)"; done
