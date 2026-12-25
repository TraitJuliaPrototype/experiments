#!/bin/bash
# finding 1003, on `next` and this stage; logs/pirate-note.log      tools-local/onnode.sh -c 4 -m 30G -t 30:00 -- bash <this>
o=$(cd "$(dirname "$0")" && pwd)/logs/pirate-note.log; : > $o
for STAGE in next join; do for SIDE in keep never; do ( export STAGE SIDE; source "$(dirname "$0")/common.sh"; header >> $o; $J --project=$WORK $AH/probes/pirate_note.jl 2>/dev/null | grep NOTE >> $o ); done; done; grep NOTE $o
