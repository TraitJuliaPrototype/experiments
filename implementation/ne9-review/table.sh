#!/bin/bash
# ne9-review: ../ne8b's standing test, or its mutants, with this review's packages and logs.
#     [JT=wt/w352c-julia] tools-local/onnode.sh -c 24 -t 1:30:00 -m 90G -- env JOBS=22 bash …/table.sh table|mutants <label> [cases or kinds…]     [SUB=<name>]
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd)
export JT=${JT:-$W/m384-julia} LIB=${LIB:-$W/ne9-tw} DB=${DB:-$W/ne9r-depot/table${SUB:-}} LOGS=$H/logs; mkdir -p $DB
s=$1; shift; exec bash $H/../ne8b/$s.sh "$@"
