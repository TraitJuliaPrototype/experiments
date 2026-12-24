#!/bin/bash
# comp: a probe: the check of the module in probes/<name>.jl (`module P … end`), in a session.  tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- bash <this> <name…>
source "$(dirname "$0")/common.sh"; arm typed
for n in "$@"; do { header; $J --project=$PROJ $H/probe.jl $H/probes/$n.jl; } > $H/logs/probe-$n.log 2>&1 & done; wait
