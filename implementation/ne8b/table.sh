#!/bin/bash
# ne8b (E-770): the kept verdict's standing test. Every case of the table from the packages' images, each in a process of its
# own, against a fresh check in the same final state; then one verdict line. A stage that changes the check, or what is
# kept, has to pass it.
#     tools-local/onnode.sh -c 16 -t 1:30:00 -m 60G -- bash wt/ne8b-exp/implementation/ne8b/table.sh <label> [cases…]
#     LOGS=<dir>  where its log goes (default logs/)
#     LIB=<TraitWorld tree> JT=<julia tree>   another arm (default wt/ne8b-tw, wt/w352-julia); FROM=source: the checking session
# Restartable: a case that has its answer under the label is not run again. Exit 0 only on "VERDICT: PASS".
source "$(dirname "$0")/common.sh"
label=$1; shift; L=${LOGS:-$H/logs}; out=$L/table-$label.log
T=$DB/tmp-$label; mkdir -p $T; JX="$J"; PK=$DB/pkgs; E=$DB/env-$ARM; rm -rf $E; mkdir -p $E
python3 $H/mkpkgs.py $PK > /dev/null; python3 $H/mkpkgs-review.py $PK > /dev/null; python3 $H/mkpkgs-ne9.py $PK > /dev/null; python3 $H/mkpkgs-ne9r.py $PK > /dev/null; cp -r $H/../ne8/pkgs/* $PK/; python3 $H/stands.py $PK/KB KB $LIB
$J --project=$E -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"); [PackageSpec(path=joinpath(\"$PK\", p)) for p in readdir(\"$PK\")]])" > $T/pkg.log 2>&1 || tail -5 $T/pkg.log
header > $out; $J --project=$E -e 'using TraitWorld' >> $out 2>&1
# (rule 5: a package's public functions state their results, written by the check's own proposals; twice, for a package whose dependency was refused before)
for i in 1 2; do ls $PK/*/src/*.jl | xargs -P ${JOBS:-14} -I{} timeout 600 $J --project=$E $H/../turn/statepkgs.jl {} 2>/dev/null; done | sort > $T/stated.log; echo "$(wc -l < $T/stated.log) packages' results written" >> $out
if [ "${FROM:-image}" = source ]; then echo "packages from source" >> $out; JX="$J --compiled-modules=existing"; else
  export JULIA_DEPOT_PATH=$DB/pkg-$ARM:$DEPOT:$R/.julia-depot:
  JULIA_NUM_PRECOMPILE_TASKS=12 $J --project=$E -e "using Pkg; Pkg.precompile()" > $T/pre.log 2>&1; fi
cases=${@:-$($J --project=$E $H/probe.jl list)}
for c in $cases; do
  grep -q '^case' $T/$c.out 2>/dev/null || { timeout 900 nice -n 10 $JX --project=$E $H/probe.jl $c > $T/$c.out 2>&1 & }
  while [ $(jobs -r | wc -l) -ge ${JOBS:-14} ]; do sleep 0.2; done; done; wait
{ grep "ERROR: LoadError: P" $T/pre.log 2>/dev/null | sort -u
  for c in $cases; do grep '^case\|^    \(image\|fresh\)\|^  (the\|^ERROR\|signal' $T/$c.out | cut -c1-600; grep -q '^case' $T/$c.out || { echo "case $c | no answer"; grep 'PackageCheckError: the\|^  [A-Za-z0-9_!#]*: [a-z]*: ' $T/$c.out | sort -u | cut -c1-600 | sed 's/^ */    refusal: /'; }; done; } >> $out
python3 $H/verdict.py $out $H/expect.txt | tee -a $out; exit ${PIPESTATUS[0]}
