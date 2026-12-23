#!/bin/bash
# one program of prog/ on one or more builds, side by side; each build's log: logs/<name>-<build>.log
#     tools-local/onnode.sh -c 8 -m 30G -t 0:30:00 -- bash <this> <name> "<program and arguments>" <build>...
source "$(dirname "$0")/env.sh"; N=$1; P=$2; shift 2
for b in "$@"; do (use $b; [ $b = vanilla ] || $J --startup-file=no -e 'using TraitWorld' > /dev/null 2>&1
  { echo "# $P | $(head_ $b)"; timeout -k 5 ${TL:-1200} $J --startup-file=no --depwarn=no $JF $H/prog/$P 2>&1; echo "# exit $?"; } | cut -c1-${WIDTH:-600} > $H/logs/$N-$b.log) & done; wait
