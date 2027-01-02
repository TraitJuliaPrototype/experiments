#!/bin/bash
# the packages' images made once, before the processes side by side.   tools-local/onnode.sh -c 16 -m 64G -- bash <this>
source "$(dirname "$0")/common.sh"; export JULIA_NUM_PRECOMPILE_TASKS=16
header; $J --project=$WORK -e 'using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' 2>&1 | tail -5
( comp_work; $J --project=$WC/env-typed-turn-tw -e 'using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables, Lab' 2>&1 | tail -5 )
$J --project=$LIB -e 'using TraitWorld, Random, Statistics, LinearAlgebra, Printf, Dates; println("DONE")'
