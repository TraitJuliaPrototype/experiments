#!/bin/bash
# E-735: a core's precompile per arm, the arms in turn, each a process of its own, <rounds> rounds on one node.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/arms.sh <label> <rounds> <tree:trial>…
#   (trial: FTA2_TRIAL's names joined by +; tree:plain runs no check)
H0=$(cd "$(dirname "$0")" && pwd); R0=$(cd "$H0/../../../.." && pwd); label=$1; rounds=$2; shift 2
for c in odecore:ODECore:ODECore tables:TraitTables:TableCore; do
  IFS=: read lab pkg mod <<< "$c"; out=$H0/logs/arms-$lab-$label.log; : > $out
  for t in $(printf '%s\n' "$@" | cut -d: -f1 | sort -u); do
    export LIB=$R0/wt/$t DEPOT=$R0/wt/ne8l-depot-arms-$t; source $H0/common.sh; header >> $out
    mkdir -p $H0/tmp-env/$t-$lab; cp $H0/env-$lab/Project.toml $H0/tmp-env/$t-$lab/
    sed "s|/[^\"]*/wt/ne8l-tw2*\"|$LIB\"|" $H0/env-$lab/Manifest.toml > $H0/tmp-env/$t-$lab/Manifest.toml
    $J --project=$H0/tmp-env/$t-$lab -e "using $pkg" > /dev/null 2>&1
  done
  for i in $(seq $rounds); do for a in "$@"; do
    IFS=: read t tr <<< "$a"
    export LIB=$R0/wt/$t DEPOT=$R0/wt/ne8l-depot-arms-$t; source $H0/common.sh
    if [ "$tr" = plain ]; then unset JULIA_TW_PACKAGE_CHECK; else export JULIA_TW_PACKAGE_CHECK=$mod; fi
    r=$(cd $H0; FTA2_TRIAL=${tr//+/,} FTA2_TIMES=1 $J --project=$H0/tmp-env/$t-$lab -e "t = time(); Base.compilecache(Base.identify_package(\"$pkg\")); println(\"precompile \", round(time() - t; digits = 2))" 2>&1 | grep '^precompile\|^\[times\|^\[package' | sed -E 's/\[package check\] \(bounds\) [^:]*: /check: /; s/.*reach ([0-9.]+), drop [0-9.]+, message ([0-9.]+).*/message \2/' | tr '\n' '|')
    echo "$a | $r" >> $out
  done; done
done
rm -rf $H0/tmp-env
