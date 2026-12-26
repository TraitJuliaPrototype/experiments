#!/bin/bash
# part 1: what REPL's load ends of the image's code, by its causes, and which of the compiler's code is made for an interpreter of unknown type, in the arms: logs/ends.log
#   tools-local/onnode.sh -c 4 -m 30G -t 30:00 -- bash <this> "<arm…>" [label]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/ends${2:+-$2}.log; for a in $1; do ( export A=$a; source $H/common.sh; echo "== REPL"; header; LIST=$TMPDIR/ends-$a.list $J $H/../cycle/probes/ends.jl REPL 2>&1 | cut -c1-300; $J $H/../cycle/probes/roots.jl REPL 2>&1 | cut -c1-260; echo "-- made for an interpreter of unknown type"; $J $H/probes/absint.jl 2>&1 | cut -c1-260 ); done > $L; grep -a "ENDED\|^   of\|^==\|COMPILER\|ENTRIES\|^CAUSE\|ERROR" $L
