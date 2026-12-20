#!/bin/bash
# W-195b: tests of tools/oracles/lim.sh (the review's cases of W-195a F4), on a compute node.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:10:00 -- bash experiments/implementation/w195b/limtest.sh
# A survivor is looked for by a marker in its command line, after the run and 2 s later.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
LIM=$H/../../tools/oracles/lim.sh; J=${J:-$R/julia-next/julia}
echo "# lim.sh $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)"
surv() { sleep 2; local n=$(pgrep -f "$1" | grep -v "^$$\$" | wc -l); echo "survivors of $1: $n"; pgrep -af "$1" | grep -v pgrep; }
echo "## 1. memory: a Julia that allocates without end, limit 2 GB, 120 s"
bash $LIM 120 2 -- $J --startup-file=no -e 'v = Any[]; while true; push!(v, zeros(UInt8, 2^20)); end'; echo "exit $?"
echo "## 1b. the same with a limit of 8 GB"
bash $LIM 120 8 -- $J --startup-file=no -e 'v = Any[]; while true; push!(v, zeros(UInt8, 2^20)); end'; echo "exit $?"
echo "## 2. time: two children of a shell, limit 8 s"
bash $LIM 8 2 -- bash -c 'sleep 3011 & sleep 3012 & wait'; echo "exit $?"; surv 'sleep 301[12]'
echo "## 3. a child in a session of its own (setsid), limit 8 s"
bash $LIM 8 2 -- bash -c 'setsid sleep 3013 & wait'; echo "exit $?"; surv 'sleep 3013'
echo "## 3b. a grandchild in a session of its own under a child, limit 8 s"
bash $LIM 8 2 -- bash -c 'bash -c "setsid sleep 3016 & wait" & wait'; echo "exit $?"; surv 'sleep 3016'
echo "## 4. its memory: a child Julia in a session of its own that holds 3 GB, limit 2 GB, 40 s"
bash $LIM 40 2 -- bash -c 'setsid '$J' --startup-file=no -e "x = ones(UInt8, 3 * 2^30); x .= 1; sleep(3014)" & wait'; echo "exit $?"; surv 'sleep\(3014\)'
echo "## 5. a command that ends by itself (exit status 3, peak line)"
bash $LIM 20 2 -- bash -c 'sleep 1; exit 3'; echo "exit $?"
