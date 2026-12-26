#!/bin/bash
# the first check of TableCore and of ODECore in a session with the engine on, a second warm, and where its time goes (../switch/prof.jl), by arms on one node: logs/prof-<arm>.log
#     tools-local/onnode.sh -c 4 -m 60G -t 1:30:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd)
for a in ${ARMS:-base switch turn}; do ( export STAGE=$a ENGINE=on; source $H0/common.sh; o=$H0/logs/prof-$a.log
  { header; $J --project=$WORK -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' 2>&1 | grep ERROR
    for m in TableCore ODECore; do $J --project=$WORK $I/switch/prof.jl $m 2>&1; done; echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } > $o; echo "## $a"; grep "^==\|^ERROR" $o ); done
