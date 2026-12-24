#!/bin/bash
# ops680.sh <label> : finding 680. ops' four modules that own a number (../ops/own-number.jl) and the ten programs of its review (bad680.jl, copied), engine on.   onnode.sh -c 4 -m 21G -t 40 -- bash <this> p1
source "$(dirname "$0")/common.sh"; export JULIA_LOAD_PATH="@:$AH/../ne10/prefs-on:@stdlib"; mkdir -p $AH/logs; T=$(mktemp -d $W/chk4-tmp/680.XXXX)
export JULIA_DEPOT_PATH=$DB/680-$(basename $LIB):$W/../.julia-depot:; J="$JT/julia --startup-file=no --project=$LIB"; $J -e 'using TraitWorld'
{ echo "julia $(git -C $JT log -1 --format=%h), TraitWorld $(basename $LIB) $(git -C $LIB log -1 --format=%h)"
  for c in A B C D; do $J $AH/../ops/own-number.jl $c 2>&1 | grep -v '^\s*@\|^Stack' | cut -c1-300 | grep -v WARNING | grep -v '^  Julia 1.12\|^  !!!' | head -3; done
  printf '%s\n' ok1 ok2 bad1 bad2 bad3 bad4 bad5 bad6 bad7 bad8 | xargs -P 4 -I{} bash -c "$J $AH/../chk2/bad680.jl {} 2>&1 | grep '^== ' > $T/{}"; for c in ok1 ok2 bad1 bad2 bad3 bad4 bad5 bad6 bad7 bad8; do cat $T/$c; done; } > $AH/logs/ops680-$1-$(basename $LIB).log
rm -r $T; cat $AH/logs/ops680-$1-$(basename $LIB).log | cut -c1-330
