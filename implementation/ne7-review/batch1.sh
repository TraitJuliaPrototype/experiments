#!/bin/bash
# The review of ne7 (julia wt/ne5r-julia d6bdd51ceb): TraitWorld ne7 fcf25c3, then ne6 6243555 (the control: before the
# stage): the review of ne6's rows (../ne6-review/rows) and this review's rows (rows/), the stage's new corpus rows; the
# probe of finding 356 (p356.jl) on both.
#     tools-local/onnode.sh -c 4 -t 2:00:00 -m 32G -- bash wt/ne7r-exp/implementation/ne7-review/batch1.sh
H=$(cd "$(dirname "$0")" && pwd); R=$(cd $H/../../../.. && pwd)
ROWS=$H/../ne6-review/rows bash $H/rows.sh ne6rows-r1 v2 v3 v4 v5 v6 v7
bash $H/rows.sh r1
SETTING=off bash $H/rows.sh present-r1
ROWS=$H/../must-refuse/rows bash $H/rows.sh corpus7-r1 rx3 e7
for lib in ne7r ne6r; do
  export LIB=$R/wt/$lib-tw DEPOT=$R/wt/$lib-depot
  source $H/common.sh
  for arm in alone afterQ; do
    { header; timeout 1200 nice -n 10 $J --project=$LIB $H/p356.jl $arm 2>&1 | filt | grep -v '^\s*$' | cut -c1-260; echo "exit ${PIPESTATUS[0]}"; } > $H/logs/p356-$lib-$arm.log
    tail -6 $H/logs/p356-$lib-$arm.log
  done
done
