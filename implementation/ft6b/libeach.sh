#!/bin/bash
# FT-6b's merge: the library's test files each in a process of its own (../ft3/libtests.jl), on julia-next with TraitWorld.
#     tools-local/onnode.sh -c 8 -t 1:30:00 -- bash experiments/implementation/ft6b/libeach.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
echo "# libeach $label $(date -Is) julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $H/logs/libeach-$label.log
nice -n 10 $R/julia-next/julia --startup-file=no --project=$R/TraitWorld $R/experiments/implementation/ft3/libtests.jl $R/TraitWorld >> $H/logs/libeach-$label.log 2>&1
grep "^PASS\|^FAIL\|Test Failed" $H/logs/libeach-$label.log | cut -c1-200
