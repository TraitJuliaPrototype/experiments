#!/bin/bash
# finding 1040: what ends the check's answers at a trimmed build in a session: logs/why1040.log.   A=base tools-local/onnode.sh -c 4 -m 30G -t 40:00 -- bash <this>
source "$(dirname "$0")/common.sh"; w=$(mktemp -d -p $TMPDIR why-XXXX); mkdir -p $w/s $w/sample; cp $R/wt/whole-root/work/*.csv $w/; cd $w; { header; $J --project=$WORK $H/probes/why1040.jl $I/sc2/sessions/schema.jl; } > $H/logs/why1040.log 2>&1; grep -a "^LOG\|^OWNERS\|^STEP\|ERROR" $H/logs/why1040.log | cut -c1-330 | head -90
