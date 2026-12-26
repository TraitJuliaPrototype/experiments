#!/bin/bash
# one gate, this library, engine on (the packages it makes see the preference): gate.sh <n93>
source "$(dirname "$0")/common.sh"; mkdir -p $W/switch-tmp/g
f=$(ls $I/gates/$1_*.jl); sed 's#join(\[envdir, "@stdlib"\]#join([envdir, "'$I'/ne8b/prefs-on", "@stdlib"]#' $f > $W/switch-tmp/g/$1.jl
[ $1 = n36 ] && echo "include(\"$f\")" > $W/switch-tmp/g/$1.jl
$J --project=$LIB $W/switch-tmp/g/$1.jl; echo "GATE $1 exit $?"
