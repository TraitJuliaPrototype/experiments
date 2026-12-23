#!/bin/bash
# m424-review: programs of prog/, each in a process.   run.sh <label> <program> ...   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; l=$1; shift; cd $H/prog
for p in "$@"; do (header; timeout ${TL:-600} $J -t 4 $p.jl; echo "exit $?") > $H/logs/$p-$l.log 2>&1 & done; wait
