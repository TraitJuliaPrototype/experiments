#!/bin/bash
# one script on this stage's trees: [STAGE=base|switch] [ENGINE=off] tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- bash q.sh <script> [args…]
source "$(dirname "$0")/common.sh"; header; exec $J --project=${PROJ:-$LIB} "$@"
