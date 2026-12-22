#!/bin/bash
# tools-local/onnode.sh -c 4 -t 30:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/holes.sh <label> <tree>…
H0=$(cd "$(dirname "$0")" && pwd); R0=$(cd "$H0/../../../.." && pwd); label=$1; shift; out=$H0/logs/holes-$label.log; : > $out
for T in "$@"; do
  export LIB=$R0/wt/$T DEPOT=$R0/wt/ne8l-depot-arms-$T; source $H0/common.sh; header >> $out
  P=$H0/tmp-warm-$T; mkdir -p $P; cp $H/env/Project.toml $P/; sed "s#wt/ne8l-tw\"#wt/$T\"#" $H/env/Manifest.toml > $P/Manifest.toml
  for w in no yes; do echo "=== $T, setting ${SETTING:-on}: ODECore's image written by a process that checked it: $w" >> $out
    if [ $w = yes ]; then export JULIA_TW_PACKAGE_CHECK=ODECore; else unset JULIA_TW_PACKAGE_CHECK; fi
    $J --project=$P -e 'using TraitWorld; Base.compilecache(Base.identify_package("ODECore"))' > /dev/null 2>&1; unset JULIA_TW_PACKAGE_CHECK
    $J --project=$P $H0/holes.jl >> $out 2>&1; done; rm -rf $P
done
