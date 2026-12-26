#!/bin/bash
# the packages' images of an arm: upstream's in the product setting and under `all`, the library and the ports in both.   A=<arm> tools-local/onnode.sh -c 16 -m 80G -t 1:30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-8} JULIA_LOAD_PATH="@:$I/mixed:@stdlib"; header
for f in "" --compile-by-facts=all; do [ $A = plain ] && [ -n "$f" ] && continue
  ( upstream; for i in 1 2; do $J $f --project=$UP -e 'using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5, Statistics, Sink' 2>&1 | tail -2; done )
  [ $A = plain ] || for i in 1 2; do $J $f --project=$WORK -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics' 2>&1 | tail -2; done
done; echo WARM
