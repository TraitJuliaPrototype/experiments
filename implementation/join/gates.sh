#!/bin/bash
# gates by pattern, in the arm STAGE, each a process, side by side: logs/gates-<label>-<stage>.log      tools-local/onnode.sh -c 16 -m 90G -t 1:00:00 -- env STAGE=join bash <this> <label> <pattern…>
source "$(dirname "$0")/common.sh"; l=$1; shift; o=$AH/logs/gates-$l-$STAGE.log; T=$(mktemp -d); export TW_ROOT=$ROOT; LIB=$ROOT/TraitWorld; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
cd $I/gates; for g in $(ls "$@"); do ( s=$(date +%s); timeout 2400 $J --project=$LIB $g > $T/$g 2>&1 < /dev/null; e=$?; echo "== ${g%.jl}: exit $e, $(( $(date +%s) - s )) s"; cut -c1-400 $T/$g | tail -40 ) > $T/$g.o & done; wait; { header; cat $T/*.o; } > $o; grep "^==" $o; rm -rf $T
