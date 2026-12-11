#!/bin/bash
# FT-6b, C-179's fix (julia ft6b 57b1ec4d98): build wt/ft3-julia, then gate n70 eight times and its closures case
# eight times (README). On a compute node:
#     tools-local/onnode.sh -c 32 -t 2:00:00 -- bash experiments/implementation/ft6b/n70fix.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
cd "$R" && tools-local/build.sh wt/ft3-julia > /dev/null 2>&1; tail -1 wt/ft3-julia/tw-build.log
grep -q "BUILD EXIT 0" wt/ft3-julia/tw-build.log || exit 1
bash $H/n70repeat.sh $label gate 8 > /dev/null; bash $H/n70repeat.sh $label closures 8 > /dev/null
grep "^gate\|^case\|^  [0-9]\|RESULT\|pass" $H/logs/n70-$label.log | tail -30
