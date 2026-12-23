#!/bin/bash
# ne9 (E-801): audit.jl.     tools-local/onnode.sh -c 4 -t 30:00 -m 16G -- bash wt/ne9-exp/implementation/ne9/stage.sh audit.sh <label>     (stage.sh copies it beside ../ne8's scripts)
source "$(dirname "$0")/common.sh"
{ header; timeout 1500 $J --project=$H/env $H/audit.jl $R/TraitTables/src/TableCore.jl; echo "exit $?"; } > $H/logs/audit-$1.log 2>&1; tail -30 $H/logs/audit-$1.log
