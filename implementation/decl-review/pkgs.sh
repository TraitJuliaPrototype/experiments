#!/bin/bash
# decl-review: pairs of real packages, precompiled apart and loaded in both orders (pkgs/); logs/pkgs-<arm>.log
#     [ARMS="new base"] tools-local/onnode.sh -c 16 -m 80G -t 1:00:00 -- bash <this> [case…]
D=$(cd "$(dirname "$0")" && pwd); CS=${*:-$(ls $D/pkgs)}
for A in ${ARMS:-new base}; do ( export ARM=$A; source $D/common.sh; T=$(mktemp -d $W/decl-rv-tmp/k.XXXX); $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  for c in $CS; do ( E=$W/decl-rv-depot/env-$A-$c; python3 $D/pkgs.py $c $LIB $E
    { echo "== $c"; for p in PkA PkB; do echo "  precompile $p: $($J --project=$E -e "using $p" 2>&1 | grep -v "^WARN\|Precompiling\|^ *[0-9]* dep" | tr '\n' ' ' | cut -c1-600)"; done
      for o in "PkA PkB" "PkB PkA"; do echo " order $o"; $J --project=$E $D/pkgs.jl $o 2>&1 | grep "^  " | cut -c1-500; done; } > $T/$c ) & done; wait
  { header; for c in $CS; do cat $T/$c; done; } > $D/logs/pkgs-$A.log; rm -rf $T ) & done; wait
