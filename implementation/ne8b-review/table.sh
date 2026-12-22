#!/bin/bash
# ne8b-review (E-766): ../ne8b/table.sh over the review's packages and cases.
# own, against a fresh check in the same final state; then one verdict line. A stage that changes the check, or what is
# kept, has to pass it.
#     tools-local/onnode.sh -c 16 -t 1:30:00 -m 60G -- bash wt/ne8r-exp/implementation/ne8b-review/table.sh <label> [cases…]
#     LIB=<TraitWorld tree> JT=<julia tree>   another arm (default wt/ne8b-tw, wt/w352-julia); FROM=source: the checking session
# Restartable: a case that has its answer under the label is not run again. Exit 0 only on "VERDICT: PASS".
source "$(dirname "$0")/common.sh"
label=$1; shift; out=$H/logs/table-$label.log
T=$DB/tmp-$label; mkdir -p $T; JX="$J"; PK=$DB/pkgs-$ARM; mkdir -p $PK; E=$DB/env-$ARM; rm -rf $E; mkdir -p $E
python3 $H/../ne8b/mkpkgs.py $PK > /dev/null; python3 $H/mkpkgs.py $PK > /dev/null; cp -r $H/../ne8/pkgs/* $PK/
$J --project=$E -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"); [PackageSpec(path=joinpath(\"$PK\", p)) for p in readdir(\"$PK\")]])" > $T/pkg.log 2>&1 || tail -5 $T/pkg.log
header > $out; $J --project=$E -e 'using TraitWorld' >> $out 2>&1
if [ "${FROM:-image}" = source ]; then echo "packages from source" >> $out; JX="$J --compiled-modules=existing"; else
  export JULIA_DEPOT_PATH=$DB/pkg-$ARM:$DEPOT:$R/.julia-depot:
  JULIA_NUM_PRECOMPILE_TASKS=12 $J --project=$E -e "using Pkg; Pkg.precompile()" > $T/pre.log 2>&1; fi
# OURS=1: the builder's own cases (../ne8b/probe.jl's) under this harness, with its expect.txt
EX=$H/expect.txt; if [ -n "$OURS" ]; then EX=$H/../ne8b/expect.txt; export CASES=$T/cases-ne8b.jl; sed -n '/^TAGS = /,/^const CASE/p' $H/../ne8b/probe.jl | head -n -1 > $CASES; fi
cases=${@:-$($J --project=$E $H/probe.jl list)}
for c in $cases; do
  grep -q '^case' $T/$c.out 2>/dev/null || { timeout 900 nice -n 10 $JX --project=$E $H/probe.jl $c > $T/$c.out 2>&1 & }
  while [ $(jobs -r | wc -l) -ge ${JOBS:-14} ]; do sleep 0.2; done; done; wait
{ grep "ERROR: LoadError\|^BoundsCheckError\|^  [a-z0-9]*: [a-z]*: " $T/pre.log 2>/dev/null | sort -u
  for c in $cases; do grep '^case\|^    \(image\|fresh\)\|^  (the\|^    ASKS\|^ERROR\|signal' $T/$c.out | cut -c1-600; grep -q '^case' $T/$c.out || echo "case $c | no answer"; done; } >> $out
python3 $H/../ne8b/verdict.py $out $EX | tee -a $out; exit ${PIPESTATUS[0]}
