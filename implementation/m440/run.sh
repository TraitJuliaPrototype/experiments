#!/bin/bash
# m440: programs of this directory, each in a process.   run.sh <label> <program> ...   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; l=$1; shift; cd $H; $J -e 'using TraitWorld'
for p in "$@"; do (header; timeout ${TL:-600} $J -t 4 $p.jl 2>&1; echo "exit $?") > $H/logs/$p-$l.log & done; wait
