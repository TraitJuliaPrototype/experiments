#!/bin/bash
# run.sh <probe.jl …>: each with the engine and with the present check (ENGINES="on off") → ../logs/probe-<name>-<on|off>.log
for e in ${ENGINES:-on off}; do for p in "$@"; do ( export ENGINE=$e; source "$(dirname "$0")/../common.sh"; o=$AH/logs/probe-$p-$e${VARIANT:+-$VARIANT}${USERV:+-$USERV}.log; { header; timeout 1200 $J --project=$LIB -t 1 $AH/probes/$p.jl; } > $o 2>&1; sed -i '/^ *@ \|^ *\[[0-9]*\] /d' $o ) & done; done; wait
