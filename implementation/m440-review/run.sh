#!/bin/bash
# m440-review: programs of this directory, each in a process, one after another.   TREE=<tree> run.sh <program> ...
source "$(dirname "$0")/common.sh"; cd $H; $J -e 'using TraitWorld'
for p in "$@"; do (header; timeout ${TL:-900} $J $p.jl 2>&1; echo "exit $?") > $H/logs/$p-$L.log; done
