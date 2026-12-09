#!/bin/bash
# FT-1b: csvdf's trimmed build on the tree given (e566/build1.sh, label ft1b2), then its binary and r25's on the data.
#     csvdf_ft1b.sh <julia tree>   -> ../e566/logs/build/w166c-w191-ft1b2-csvdf.build.log, logs/ft1b-csvdf-run.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); E=$R/experiments/implementation/e566
JULIA_TREE=$1 bash $E/build1.sh csvdf ft1b2
for l in r25 ft1b2; do
  echo "== $l"; $E/out/w166c-w191-$l-csvdf $R/forks/data/people.csv; echo "exit $?"
done > $H/logs/ft1b-csvdf-run.log 2>&1
