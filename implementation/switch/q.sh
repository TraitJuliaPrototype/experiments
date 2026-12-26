#!/bin/bash
# one script with this stage's library, engine on: tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- [STAGE=base] bash q.sh <script> [args…]
source "$(dirname "$0")/common.sh"; exec $J --project=${PROJ:-$LIB} "$@"
