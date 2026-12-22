#!/bin/bash
# tools-local/onnode.sh -c 4 -t 40:00 -m 48G -- bash wt/ne8l-exp/implementation/ne8-locate/crash2.sh <label> <tree>…
H0=$(cd "$(dirname "$0")" && pwd); R0=$(cd "$H0/../../../.." && pwd); label=$1; shift; out=$H0/logs/crash-$label.log; : > $out
for T in "$@"; do
  export LIB=$R0/wt/$T DEPOT=$R0/wt/ne8l-depot-arms-$T; source $H0/common.sh; header >> $out
  P=$H0/tmp-crash-$T; mkdir -p $P; cp $H/env/Project.toml $P/; sed "s#wt/ne8l-tw\"#wt/$T\"#" $H/env/Manifest.toml > $P/Manifest.toml
  $J --project=$P -e 'using TraitWorld, ODECore' > /dev/null 2>&1
  for a in ${ARMS:-"12,full"}; do
    o=$($J --project=$P $H0/crash.jl ${a//,/ } 2>&1); r=$?
    echo "$T, $a: exit $r; $(echo "$o" | grep -m1 '^1 \|done') $(echo "$o" | grep -m1 'signal') $(echo "$o" | sed -n '/signal/,$p' | grep ' at ' | head -4 | sed 's#/p/.*/##' | cut -c1-90 | tr '\n' ';')" >> $out
  done
  rm -rf $P
done
