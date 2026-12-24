#!/bin/bash
# julia on the stage's project, on a node: j.sh <log> <script> [args]     tools-local/onnode.sh -c 4 -m 16G -- bash <this> …
source /p/projects/coen/julia-trait-bound/wt/prt-exp/implementation/prt/env.sh
log=$1; shift; { head_of; $J --startup-file=no --project=$WORK "$@"; echo "exit $?"; } > $log 2>&1
