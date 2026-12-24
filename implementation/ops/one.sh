#!/bin/bash
# ops: one program, its log in logs/<program>-<label>.log.   [JT= LIB= SETTING= PROJ=] onnode.sh -c 4 -m 20G -t 30:00 -- bash <this> <program.jl> <label> [args…]
source "$(dirname "$0")/common.sh"; f=$1 l=$2; shift 2; cd $H; o=$LOGS/$(basename $f .jl)-$l.log
{ header; timeout ${TL:-1800} $J --project=${PROJ:-$LIB} $f "$@"; echo "exit $?"; } > $o 2>&1; tail -n ${TAIL:-20} $o | cut -c1-${CUT:-300}
