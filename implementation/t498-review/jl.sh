#!/bin/bash
# One script with the library of a build, on the stdlib only:   jl.sh <base|fix> <script> [args]      log: logs/<script>-<build>.log
source "$(dirname "$0")/env.sh"; b=$1; use $b; shift; s=$1; shift; export JULIA_LOAD_PATH="$DEP/pkgs:@stdlib"; L=$H/logs/$(basename $s .jl)-$b${TAG:-}.log
{ head_ $b; timeout ${TL:-1200} $J --startup-file=no $H/prog/$s "$@" 2>&1; echo "exit $?"; } > $L; tail -1 $L
