#!/bin/bash
# The replay of every method through every reading (E-860), 12 shares side by side:   sweep.sh <base|fix> <std|demo|forks|nd>
# Output: out/<build>-<env>/*.tsv (not committed); the log: logs/sweep-<build>-<env>.log
source "$(dirname "$0")/env.sh"; use $1; e=$2; N=${SLURM_CPUS_PER_TASK:-12}; [ $N -gt 12 ] && N=12
O=$H/out/$1-$e; mkdir -p $O; rm -f $O/*.tsv
case $e in
  demo) P="CairoMakie Distributions Interpolations IntervalArithmetic OffsetArrays PlainODE PlainPlots PlainTables StaticArrays StatsBase TraitCSV TraitDifferentialEquations TraitMakie TraitTables Unitful" ;;
  forks) P="CSV DataFrames InlineStrings PooledArrays Statistics Tables" ;;
  nd) P="Graphs NetworkDynamics Static SymbolicIndexingInterface TraitDifferentialEquations" ;;
  std) export JULIA_LOAD_PATH="$DEP/pkgs:@stdlib"; P="$(cd $JT/usr/share/julia/stdlib/v1.13 && ls -d [A-Z]*/ | tr -d / | tr '\n' ' ')" ;;
esac
[ $e = std ] || export JULIA_PROJECT=$(envdir $e)
{ head_ $1; for i in $(seq 0 $((N-1))); do $J --startup-file=no $H/prog/sweep.jl $O/$i.tsv $i/$N $P > $O/$i.log 2>&1 & done; wait
  cat $O/0.log; grep -h "^read:" $O/*.log; grep -LE "^read:" $O/*.log | sed 's/^/NOT FINISHED /'; } > $H/logs/sweep-$1-$e.log
tail -3 $H/logs/sweep-$1-$e.log
