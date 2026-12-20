#!/bin/bash
# w336b: nsp347.jl nspfirst with the member checks' trace (JULIA_MEMBER_CHECKS_REPORT=2), on one tree
H=$(cd "$(dirname "$0")/.." && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
T=$R/$1; LIB=$R/$2; F=${3:-$H/../w336-review/prog/nsp347.jl}; shift 3
export JULIA_DEPOT_PATH=$R/wt/w336b-depot/session-dbg:$R/.julia-depot: JULIA_PKG_OFFLINE=true
JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $T/julia --startup-file=no --project=$LIB $F nspfirst "$@" 2>&1 | grep -vE "^variants: nspfirst: (the entry|nsp\(::Grow\)'s)" | cut -c1-400
