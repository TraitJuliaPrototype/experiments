#!/bin/bash
# The stage's rows under each arm (E-732): tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/newrows.sh <label>
H=$(cd "$(dirname "$0")" && pwd); export ROWS=$H/rows
for a in none constprop constall; do FTA2_TRIAL=$a bash $H/rows.sh new-$a-$1; done
SETTING=off bash $H/rows.sh new-present-$1
