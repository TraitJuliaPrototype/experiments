#!/bin/bash
# E-905: flips.jl over what a session has loaded.  flips.sh <label> <build> <trait|model> <project or -> [package...]
#     tools-local/onnode.sh -c 4 -m 30G -t 0:30:00 -- bash <this> base-fix-trait fix trait - Dates LinearAlgebra ...
# The log: logs/flips-<label>.log (the summary) and logs/flips-<label>.txt (one line per pair whose order changes).
# EXTRA_DEPOT: a depot read for compiled caches after the review's own, never written to.
source "$(dirname "$0")/env.sh"; L=$1; B=$2; M=$3; PR=$4; shift 4
use $B; [ -n "${EXTRA_DEPOT:-}" ] && export JULIA_DEPOT_PATH=$DEP:$EXTRA_DEPOT:$R/.julia-depot:
[ "$PR" != - ] && { unset JULIA_LOAD_PATH; PRJ=--project=$PR; }
{ echo "# flips.jl $M $* | $(head_ $B) | project ${PR}"; timeout -k 5 ${TL:-1500} $J --startup-file=no --depwarn=no ${PRJ:-} $H/prog/flips.jl $M $H/logs/flips-$L.txt "$@" 2>&1; echo "# exit $?"; } | cut -c1-900 > $H/logs/flips-$L.log
tail -25 $H/logs/flips-$L.log
