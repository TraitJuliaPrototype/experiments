#!/bin/bash
# comp's six packages checked, engine on (../comp/check.sh): verdicts, faults, assumptions. logs/comp/check-<label>.log
#     [STAGE=base] tools-local/onnode.sh -c 12 -m 60G -t 30:00 -- bash <this> <label> [package…]
source "$(dirname "$0")/common.sh"; export LIB JT LOGS=$AH/logs/comp WORK=$W/switch-comp-work DB=$W/switch-comp-depot
exec bash $I/comp/check.sh "$@"
