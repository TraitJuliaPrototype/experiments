#!/bin/bash
# ne8b-review: a script of this directory against the library.   run.sh <label> <script.jl> [args…]   (SETTING=on|off, LIB=…)
source "$(dirname "$0")/common.sh"
l=$1; s=$2; shift 2; o=$H/logs/$l.log; header > $o
E=$DB/run-$ARM; mkdir -p $E; [ -f $E/Manifest.toml ] || $J --project=$E -e "using Pkg; Pkg.develop(path=\"$LIB\")" > $E/pkg.log 2>&1
timeout ${TMO:-1500} $J --project=$E $H/$s "$@" >> $o 2>&1; echo "exit $?" >> $o
