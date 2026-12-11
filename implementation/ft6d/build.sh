#!/bin/bash
# FT-6d: build the julia tree wt/ft3-julia (branch ft6d), alone. On a compute node:
#     tools-local/onnode.sh -c 32 -t 2:00:00 -- bash experiments/implementation/ft6d/build.sh [tree]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); tree=${1:-wt/ft3-julia}
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
cd "$R" && tools-local/build.sh $tree > /dev/null 2>&1; tail -1 $tree/tw-build.log
git -C $tree log --oneline -1
grep -q "BUILD EXIT 0" $tree/tw-build.log
