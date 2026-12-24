#!/bin/bash
# the gate n258 and the gates of the policies on a tree.   tools-local/onnode.sh -c 8 -m 30G -t 40:00 -- bash <this> <julia tree> ['<pattern>'…]
R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; T=$1; shift; export JULIA_DEPOT_PATH=$R/wt/ord-depot/gates-$(basename $T):$R/.julia-depot: TW_ROOT=$R JULIA_PKG_PRECOMPILE_AUTO=0
G=$R/wt/ord-exp/implementation/gates; U=$R/wt/ord-exp/implementation; LIB=$R/wt/chk1-snap
$T/julia --startup-file=no --project=$U -e 'using Traits' ; for p in "${@:-n258_*}"; do for g in $G/$p.jl; do
  P=$U; grep -q '^# project: TraitWorld' $g && P=$LIB
  ( out=$($T/julia --startup-file=no --project=$P $g 2>&1 < /dev/null); rc=$?; [ $rc = 0 ] && echo "PASS $(basename $g)" || { echo "FAIL $(basename $g) (exit $rc)"; echo "$out" | head -${LINES_:-12} | cut -c1-300 | sed 's/^/    /'; } ) &
  while [ $(jobs -r | wc -l) -ge ${JOBS:-8} ]; do wait -n; done; done; done; wait
