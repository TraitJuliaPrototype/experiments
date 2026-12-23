#!/bin/bash
# ne10 (E-900): ../ne8b's standing test, or its mutants, on this stage's trees, its logs here.
#     tools-local/onnode.sh -c 24 -t 1:30:00 -m 90G -- env JOBS=22 bash wt/ne10-exp/implementation/ne10/table.sh table <label> [cases…]
#     … table.sh mutants <label> [kind…]       [SUB=<name>: packages of its own, for a run beside another]
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd)
export JT=${JT:-$W/m391r-julia} LIB=${LIB:-$W/ne10-tw} DB=${DB:-$W/ne10-depot/table${SUB:-}} LOGS=$H/logs; mkdir -p $DB
s=$1; shift; exec bash $H/../ne8b/$s.sh "$@"
