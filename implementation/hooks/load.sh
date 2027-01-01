#!/bin/bash
# Step 1: does each package precompile and load on each build? One process per package; the second run times the load.
#   onnode.sh -c 16 -- bash load.sh <build>
source "$(dirname "$0")/common.sh"
b=$1
for p in TraitWorld ForwardDiff Enzyme Mooncake Symbolics; do
  [ $b = v ] && [ $p = TraitWorld ] && continue
  log=$L/load-$b-$p.log
  jl $b -e "@time using $p" > $log 2>&1; rc1=$?
  jl $b -e "println(VERSION, \" \", Base.GIT_VERSION_INFO.commit_short); @time using $p; println(\"loaded $p\")" >> $log 2>&1; rc=$?
  echo "$b $p precompile-run=$rc1 load-run=$rc $(grep -m1 -E '^ERROR|^LoadError|Failed to precompile|ERROR:' $log | cut -c1-200)"
done
