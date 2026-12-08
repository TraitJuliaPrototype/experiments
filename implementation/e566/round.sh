#!/bin/bash
# W-191: a whole round on a node: the images and the session check (iterate.sh), the flows into set places
# (callers.sh), then each program's trimmed build (build1.sh).  PROGS="csvdf city_report" round.sh <label>
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- experiments/implementation/e566/round.sh <label>
H=$(cd "$(dirname "$0")" && pwd)
PROGS=${PROGS:-"csvdf city_report"}
PROGS="$PROGS" bash "$H/iterate.sh" "$1" > /dev/null 2>&1
for p in $PROGS; do
  bash "$H/callers.sh" "$p" NOMATCH 1 > /dev/null 2>&1
  bash "$H/build1.sh" "$p" "$1" > "$H/logs/round-$1-$p.build.txt" 2>&1
done
echo "round $1 done"
