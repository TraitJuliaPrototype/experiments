#!/bin/bash
# the packages' images made once, before the processes side by side
H=$(cd "$(dirname "$0")" && pwd); source $H/common.sh
$J --project=$WORK -e 'using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' 2>&1 | tail -${N:-60}
