#!/bin/bash
# ne8-review (E-760): the probe table.   tools-local/onnode.sh -c 16 -t 1:30:00 -m 60G -- bash <this> <label> [cases…]
source "$(dirname "$0")/common.sh"
label=$1; shift; out=$H/logs/probe-$label.log # FROM=source: the packages checked in the case's own process (the checking session)
T=$DB/tmp-$label; mkdir -p $T; JX="$J"
PK=$DB/pkgs; E=$DB/env-$ARM; mkdir -p $E
names=$(python3 $H/mkpkgs.py $PK)
$J --project=$E -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"); [PackageSpec(path=joinpath(\"$PK\", p)) for p in readdir(\"$PK\")]])" > $T/pkg.log 2>&1 || tail -5 $T/pkg.log
{ header
  $J --project=$E -e 'using TraitWorld'
  if [ "${FROM:-image}" = source ]; then echo "packages from source"; JX="$J --compiled-modules=existing"; else
  export JULIA_DEPOT_PATH=$DB/pkg-$ARM:$DEPOT:$R/.julia-depot:
  JULIA_NUM_PRECOMPILE_TASKS=12 $J --project=$E -e "using Pkg; Pkg.precompile()" > $T/pre.log 2>&1
  grep "ERROR: LoadError: B" $T/pre.log | sort -u; fi
  for c in ${@:-$($J --project=$E $H/probe.jl list)}; do
    [ -s $T/$c.out ] && grep -q '^case' $T/$c.out || { timeout 900 nice -n 10 $JX --project=$E $H/probe.jl $c > $T/$c.out 2>&1 & }
    while [ $(jobs -r | wc -l) -ge 12 ]; do sleep 0.2; done; done; wait
  for c in ${@:-$($J --project=$E $H/probe.jl list)}; do grep '^case\|^    \(image\|fresh\)\|^  (the\|^ERROR\|signal' $T/$c.out | cut -c1-600; grep -q '^case' $T/$c.out || echo "case $c | no answer"; done
  echo "wrong acceptances: $(cat $T/*.out | grep -c 'WRONG ACC'); passes held wrongly, the dependent refused otherwise: $(cat $T/*.out | grep -c 'PASS HELD'); stricter: $(cat $T/*.out | grep -c '| stricter'); same: $(cat $T/*.out | grep -c '| same')"; } 2>&1 | tee $out | grep 'node\|^case\|LoadError\|wrong acc'
