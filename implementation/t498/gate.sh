#!/bin/bash
# One gate with the library of a build:   gate.sh <base|fix> <gate>      log: logs/<gate>-<build>.log
source "$(dirname "$0")/env.sh"; use $1
{ head_ $1; timeout 1500 $J --startup-file=no --project=$LIB $H/../gates/$2.jl 2>&1; echo "exit $?"; } > $H/logs/$2-$1.log; tail -2 $H/logs/$2-$1.log
