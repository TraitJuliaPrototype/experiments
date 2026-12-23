#!/bin/bash
# one program of prog/, with the report, without it, or both; each log: logs/<name>-<library>.log
#     tools-local/onnode.sh -c 8 -m 30G -t 0:30:00 -- bash <this> <name> "<program and arguments>" with|without...
source "$(dirname "$0")/env.sh"; N=$1; P=$2; shift 2
for b in "$@"; do (use $b; $J --startup-file=no -e 'using TraitWorld' 2>&1 | tail -40
  { echo "# $P${JULIA_TW_STRICT:+ (strict)} | $(head_ $b)"; timeout -k 5 ${TL:-1200} $J --startup-file=no --depwarn=no $H/prog/$P 2>&1; echo "# exit $?"; } | cut -c1-900 > $H/logs/$N${JULIA_TW_STRICT:+-strict}-$b.log) & done; wait
