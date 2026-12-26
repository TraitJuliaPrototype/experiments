#!/bin/bash
# the ports and the packages of comp precompiled in the stage's depot; first.   tools-local/onnode.sh -c 16 -m 100G -t 1:00:00 -- <this>
source "$(dirname "$0")/common.sh"; header
JULIA_NUM_PRECOMPILE_TASKS=12 $J --project=$ROOT/work -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations'
source $AH/comp.sh; $J --project=$PROJ -e 'using Lab, TextTables, SortedMaps, RingBuffers'
