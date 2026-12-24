#!/bin/bash
# ops-review: the plain instances that a package with a new number ends (../ops/ended.jl's session and count).   onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this> <label> <package…>
source "$(dirname "$0")/common.sh"; l=$1; shift; { header;  $J --project=${PROJ:-$W/env} $H/${PROG:-ended.jl} "$@"; echo "exit $?"; } > $LOGS/ended-$l.log 2>&1
grep "^PLAIN\|^LOAD\|^   MINE\|^   OF\|^   BY\|^exit\|ERROR" $LOGS/ended-$l.log | cut -c1-230
