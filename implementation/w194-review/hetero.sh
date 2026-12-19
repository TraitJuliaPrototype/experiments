#!/bin/bash
# W-194 review (E-624): hetero.jl in a process of a trimmed build on the fix, next and vanilla, each under 3 GB and 120 s,
# with the queue's report. Log: logs/hetero.log.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:20:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
L=$H/logs/hetero.log; echo "# hetero $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
for t in "fix wt/w194-julia" "next julia-next" "vanilla julia-vanilla"; do set -- $t; J=$R/$2/julia
  JULIA_NAMED_INSTANCES_REPORT=1 nice -n 10 $J --startup-file=no -e "
    include(\"$H/../w194/guard.jl\")
    status, peak, dt, out = guarded(\`$J --startup-file=no --trim=safe --experimental $H/hetero.jl\`; rss_mb = 3000, seconds = 120, log = \"$H/logs/hetero-$1.log\")
    println(\"$1: \", status, \", \", round(dt, digits = 1), \" s, peak \", peak, \" MB\")" >> $L 2>&1
  grep -vE "^\s+(@|\[)" $H/logs/hetero-$1.log | grep -E "^(#|session|the verifier|hetero|  instance|named instances|  left|    named by|    more complex)|unresolved" | cut -c1-220 >> $L
done
cat $L
