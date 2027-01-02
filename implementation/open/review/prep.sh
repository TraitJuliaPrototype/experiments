#!/bin/bash
# the packages' images once, before processes side by side
source "$(dirname "$0")/common.sh"; header
$J --project=$WORK -e 'using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations; println("loaded")' 2>&1 | tail -20
$J --project=$LIB -e 'using TraitWorld; println("lib loaded")' 2>&1 | tail -5
