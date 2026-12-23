#!/bin/bash
# Gate n75 (a load compiles almost nothing) with the workspace's forks and the library of TW_ROOT: from a worktree of this
# repository the gate looks for the forks at a path that is not there (known, 289), so it says nothing about a stage's library.
#     (TW_ROOT exported in the job) tools-local/onnode.sh -c 4 -m 20G -t 0:20:00 -- bash <this> with|without
source "$(dirname "$0")/env.sh"; export JULIA_DEPOT_PATH=$R/wt/s550-depot-n75-$1:$R/.julia-depot:; unset JULIA_LOAD_PATH
{ echo "# gate n75 | $(head_ $1)"
  ROOT=$R $J --startup-file=no --project=$R/TraitWorld -e 's = read(ARGS[1], String); r = replace(s, r"^R = .*$"m => "R = ENV[\"ROOT\"]"); @assert r != s; include_string(Main, r)' \
    $H/../gates/n75_load_compiles.jl 2>&1 | grep '^precompile\|AssertionError\|n75_load' | cut -c1-300; } > $H/logs/n75-$1.log; cat $H/logs/n75-$1.log
