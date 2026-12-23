#!/bin/bash
# E-905 (d): report_all.jl over what a session has loaded.  report_all.sh <label> <project or -> [package...]
#     tools-local/onnode.sh -c 4 -m 30G -t 0:30:00 -- bash <this> TraitMakie /path/to/TraitMakie TraitMakie
# The log: logs/report_all-<label>.log. EXTRA_DEPOT: a depot read for compiled caches, never written to.
source "$(dirname "$0")/env.sh"; L=$1; PR=$2; shift 2
use fix; [ -n "${EXTRA_DEPOT:-}" ] && export JULIA_DEPOT_PATH=$DEP:$EXTRA_DEPOT:$R/.julia-depot:
[ "$PR" != - ] && { unset JULIA_LOAD_PATH; PRJ=--project=$PR; }
{ echo "# report_all.jl $* | $(head_ fix) | project ${PR}"; timeout -k 5 ${TL:-1500} $J --startup-file=no --depwarn=no ${PRJ:-} $H/prog/report_all.jl "$@" 2>&1; echo "# exit $?"; } | cut -c1-900 > $H/logs/report_all-$L.log
tail -8 $H/logs/report_all-$L.log
