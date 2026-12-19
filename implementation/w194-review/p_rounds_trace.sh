#!/bin/bash
# W-194 review (E-625): p_rounds_trace.jl on a julia tree under 4 GB and PLIMIT s (default 120), the library (TraitWorld)
# in the review's depot. Log: logs/p_rounds_trace-<label>.log.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:20:00 -- bash <this> <label> <julia tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; J=$T/julia; LIB=$R/TraitWorld
export JULIA_DEPOT_PATH=$R/wt/w194-review-depot/$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/p_rounds_trace-$label.log
echo "# p_rounds_trace $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $2 $(git -C $T log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 timeout -s KILL 900 $J --startup-file=no --project=$LIB -e 'using TraitWorld' >> $L 2>&1
nice -n 10 $J --startup-file=no -e "
  include(\"$H/../w194/guard.jl\")
  status, peak, dt, out = guarded(\`$J -t 2 --startup-file=no --project=$LIB $H/p_rounds_trace.jl\`; rss_mb = 4000, seconds = ${PLIMIT:-120}, log = \"$H/logs/p_rounds_trace-$label.out\")
  println(\"p_rounds_trace: \", status, \", \", round(dt, digits = 1), \" s, peak \", peak, \" MB\")" >> $L 2>&1
cut -c1-220 $H/logs/p_rounds_trace-$label.out >> $L
cat $L
