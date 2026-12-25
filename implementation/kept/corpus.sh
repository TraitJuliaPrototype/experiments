#!/bin/bash
# corpus.sh: the must-refuse corpus with what its checks keep, and with nothing kept, side by side; the rows' lines compared
source "$(dirname "$0")/env.sh"; head_of; O=$TMPDIR/corpus; mkdir -p $O; L=$R/wt/keep-root/TraitWorld; export JULIA_SESSION_STORE=0
for m in true false; do $J --startup-file=no --project=$L -e "using TraitWorld; TraitWorld._KEEP_CHECKS[] = $m; empty!(ARGS); push!(ARGS, \"-v\"); include(\"$KH/../must-refuse/run.jl\")" > $O/kept-$m 2>&1 & done; wait
for m in true false; do echo "kept $m: $(grep '^rows:' $O/kept-$m)"; done
cmp $O/kept-true $O/kept-false && echo "the same, line by line" || diff $O/kept-true $O/kept-false | head -60
